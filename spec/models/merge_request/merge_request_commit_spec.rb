# frozen_string_literal: true

require 'spec_helper'

# This spec describes a hypothetical tree structure for merge request commits.
RSpec.describe 'merge_request_commit' do

  let(:merge_request_commit) do
    Class.new(ApplicationRecord) do
      self.table_name = '_test_merge_request_commits'
      self.primary_key = :id
      scope :in_branch_segment, ->(merge_request_id:, branch_parent_id:, branch_child_id:, segment_end_id:) do
        where(merge_request_id: merge_request_id,
          branch_parent_id: branch_parent_id,
          branch_child_id: branch_child_id,
          id: ..segment_end_id)
      end

      def immediate_children
        self.class.where(merge_request_id: self.merge_request_id, parent_id: self.id)
      end

      def self_and_ancestors_in_segment
        self.class.in_branch_segment(
          merge_request_id: self.merge_request_id,
          branch_parent_id: self.branch_parent_id,
          branch_child_id: self.branch_child_id,
          segment_end_id: self.id
        ).order(id: :desc)
      end

      def ancestors_to_root
        all_ancestors = []

        current_node = self
        loop do
          segment = current_node.self_and_ancestors_in_segment
          all_ancestors.concat(segment)
          break if current_node.branch_parent_id.nil? # This means this segment goes all the way to the root

          current_node = self.class.find_by!(
            merge_request_id: current_node.merge_request_id,
            id: current_node.branch_parent_id
          )
        end

        all_ancestors
      end
    end
  end

  before do
    ApplicationRecord.connection.execute(<<~SQL)
      CREATE TABLE _test_merge_request_commits (
          id bigserial not null,
          merge_request_id bigint not null,
          sha text not null, -- should be bytea eventually, this lets us use shorter shas in testing
          parent_id bigint, -- null if root
          branch_parent_id bigint, -- null if on a segment from the root
          branch_child_id bigint not null,
          primary key (id, merge_request_id),
          foreign key (parent_id, merge_request_id)
              references _test_merge_request_commits (id, merge_request_id),
           -- can refer to this same row if root of tree, so must be deferrable for inserts
          foreign key (branch_child_id, merge_request_id)
              references _test_merge_request_commits (id, merge_request_id)
              deferrable initially deferred,
          foreign key (branch_parent_id, merge_request_id)
              references _test_merge_request_commits (id, merge_request_id),
          foreign key (merge_request_id) references merge_requests (id)
      ) partition by range(merge_request_id);

      create index on _test_merge_request_commits (merge_request_id, branch_parent_id, branch_child_id, id);

      create table _test_merge_request_commits_1M partition of _test_merge_request_commits for values from (1) to (1000000);
    SQL
  end

  def add_commit_to_mr(mr, parent_commit_sha:, commit_sha:)
    if merge_request_commit.where(merge_request_id: mr.id, sha: commit_sha).exists?
      # A record exists, skip
      return
    end

    # Parent can be null if it's the beginning of a chain, but load it if it isn't.
    # Should already exist because we would have inserted it on a previous loop iteration

    if parent_commit_sha.nil?
      merge_request_commit.transaction do
        # This is the root of a new tree
        mr_commit = merge_request_commit.create!(
          merge_request_id: mr.id,
          sha: commit_sha,
          parent_id: nil,
          branch_parent_id: nil,
          branch_child_id: 0, # Will fill in with this row's own id
        )
        mr_commit.update!(branch_child_id: mr_commit.id)
      end
      return
    end

    parent = merge_request_commit.find_by!(merge_request_id: mr.id, sha: parent_commit_sha)
    # We know any children in the database are not the child commit because we would have skipped above
    is_branch_point = parent.immediate_children.exists?

    # Common case - not a branch point.
    unless is_branch_point
      merge_request_commit.create!(
        merge_request_id: mr.id,
        sha: commit_sha,
        parent_id: parent.id,
        branch_parent_id: parent.branch_parent_id, # If this isn't a branch, inherit the branch info from parent
        branch_child_id: parent.branch_child_id
      )
      return
    end

    # Rare case: this is a branch point.
    merge_request_commit.transaction do
      mr_commit = merge_request_commit.create!(
        merge_request_id: mr.id,
        sha: commit_sha,
        parent_id: parent.id,
        branch_parent_id: parent.id, # If this isn't a branch, inherit the branch info from parent
        branch_child_id: 0 # Will fill in own row's id
      )
      mr_commit.update!(branch_child_id: mr_commit.id)
    end
  end

  def add_commits_to_mr(mr, commits)
    commits.zip([nil] + commits) do |(sha, parent_sha)|
      add_commit_to_mr(mr, parent_commit_sha: parent_sha, commit_sha: sha)
    end
  end

  context 'with one mr' do
    let_it_be(:merge_request) { create :merge_request }
    it 'works for a linear relationship' do
      sha_tree = ['A', 'B', 'C', 'D']
      add_commits_to_mr(merge_request, sha_tree)

      leaf_commit = merge_request_commit.find_by!(merge_request_id: merge_request.id, sha: 'D')

      ancestry = leaf_commit.ancestors_to_root

      expect(ancestry.map(&:sha)).to eq(sha_tree.reverse)
    end


    it 'works for a branching structure' do
      path_1 = ['A', 'B', 'C', 'D']
      path_2 = ['A', 'B', 'E', 'F']

      add_commits_to_mr(merge_request, path_1)
      add_commits_to_mr(merge_request, path_2)

      path_1_leaf = merge_request_commit.find_by!(merge_request_id: merge_request.id, sha: 'D')
      path_2_leaf = merge_request_commit.find_by!(merge_request_id: merge_request.id, sha: 'F')

      path_1_ancestry = path_1_leaf.ancestors_to_root
      path_2_ancestry = path_2_leaf.ancestors_to_root

      expect(path_1_ancestry.map(&:sha)).to eq(path_1.reverse)
      expect(path_2_ancestry.map(&:sha)).to eq(path_2.reverse)
    end
  end

  Node = Data.define(:sha, :parents) do
    def make_child(child_sha)
      Node.new(sha: child_sha, parents: [self])
    end
    def ancestors_to_root
      if self.parents.length > 1
        raise "does not support non-tree graphs yet"
      end
      if self.parents.empty?
        return [self]
      end
      [self] + self.parents.first.ancestors_to_root
    end
  end


  let_it_be(:merge_request) { create :merge_request }
  it 'fuzzes' do
    rng = Random.new(123)

    # Add weights here to influence likelihood during the fuzz operation
    choices = [
      [:extend_chain] * 5,
      [:add_branch] * 2,
      :add_root
    ].flatten

    shas = (1..).lazy.map { |i| "sha#{i}" }

    choose_from_array = lambda do |arr|
      arr[rng.rand(arr.length)]
    end

    next_choice = lambda do
      choose_from_array.call(choices)
    end

    all_nodes = [Node.new(sha: shas.next, parents: [])]
    add_commit_to_mr(merge_request, parent_commit_sha: nil, commit_sha: all_nodes[0].sha)

    50.times do
      case next_choice.call
      when :extend_chain
        parent_shas = Set.new(all_nodes.map(&:parents).flatten.map(&:sha))
        ends_of_chains = all_nodes.select { |n| !parent_shas.include?(n.sha) }
        node_to_extend = choose_from_array.call(ends_of_chains)
        new_sha = shas.next
        all_nodes << node_to_extend.make_child(new_sha)
        add_commit_to_mr(merge_request, parent_commit_sha: node_to_extend.sha, commit_sha: new_sha)
      when :add_branch
        parent_shas = Set.new(all_nodes.map(&:parents).flatten.map(&:sha))
        if parent_shas.empty?
          next # Empty if the current tree has just one commit in it
        end
        sha_to_extend = choose_from_array.call(parent_shas.to_a)
        node_to_extend = all_nodes.find { |n| n.sha == sha_to_extend }
        new_sha = shas.next
        all_nodes << node_to_extend.make_child(new_sha)
        add_commit_to_mr(merge_request, parent_commit_sha: node_to_extend.sha, commit_sha: new_sha)
      when :add_root
        new_sha = shas.next
        all_nodes << Node.new(sha: new_sha, parents: [])
        add_commit_to_mr(merge_request, parent_commit_sha: nil, commit_sha: new_sha)
      end
    end

    all_nodes.each do |node|
      expected_chain = node.ancestors_to_root.map(&:sha)
      actual_chain = merge_request_commit
                       .find_by!(merge_request_id: merge_request.id, sha: node.sha)
                       .ancestors_to_root.map(&:sha)
      expect(actual_chain).to eq(expected_chain)
    end
    puts(nodes_to_mermaid) # if you're interested in rendering with mermaid
  end

  def nodes_to_mermaid
    graph_contents = merge_request_commit.all.map do |commit|
      parent = merge_request_commit.find_by(id: commit.parent_id)
      if parent
        "    #{commit.sha} --> #{parent.sha}\n"
      else
        "    #{commit.sha}\n"
      end
    end.join('')

    "graph TD\n#{graph_contents}"
  end

end
