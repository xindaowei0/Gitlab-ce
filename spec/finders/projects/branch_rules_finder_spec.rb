# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Projects::BranchRulesFinder, feature_category: :source_code_management, type: :model do
  let_it_be(:project) { create(:project, :repository) }
  let_it_be(:all_branches_rule) { Projects::AllBranchesRule.new(project) }
  let_it_be(:custom_rules) { [all_branches_rule] }

  let(:protected_branches) { project.protected_branches.sorted_by_name }
  let(:finder) do
    described_class.new(project, custom_rules: custom_rules, protected_branches: protected_branches)
  end

  describe '#execute' do
    subject(:page) { finder.execute(after: cursor, limit: limit) }

    let(:cursor) { nil }
    let(:limit) { 20 }

    it 'returns a page struct with expected attributes' do
      expect(page).to be_a(described_class::Page)
      expect(page).to respond_to(:rules, :end_cursor, :has_next_page)
    end

    describe 'limit parameter' do
      context 'when limit is nil' do
        let(:limit) { nil }

        it 'defaults to 20' do
          create_list(:protected_branch, 25, project: project) # rubocop:disable FactoryBot/ExcessiveCreateList -- Needed for testing page size

          expect(page.rules.size).to eq(20)
        end
      end

      context 'when limit exceeds maximum' do
        let(:limit) { 150 }

        it 'caps at 100' do
          create_list(:protected_branch, 110, project: project) # rubocop:disable FactoryBot/ExcessiveCreateList -- Needed for testing page size

          expect(page.rules.size).to eq(100)
        end
      end

      context 'when limit is 1' do
        let(:limit) { 1 }

        it 'returns only one rule' do
          create_list(:protected_branch, 5, project: project)

          expect(page.rules.size).to eq(1)
          expect(page.has_next_page).to be true
        end
      end
    end

    context 'with no protected branches' do
      context 'when limit is greater than custom rules count' do
        let(:limit) { 20 }

        it 'returns only custom rules' do
          expect(page.rules).to eq(custom_rules)
          expect(page.has_next_page).to be false
          expect(page.end_cursor).to be_nil
        end
      end

      context 'when limit equals custom rules count' do
        let(:limit) { 1 }

        it 'returns all custom rules with no next page' do
          expect(page.rules).to eq(custom_rules)
          expect(page.has_next_page).to be false
        end
      end

      context 'when limit is less than custom rules count' do
        let(:custom_rule_2) { Projects::AllBranchesRule.new(project) }
        let(:custom_rules) { [all_branches_rule, custom_rule_2] }
        let(:limit) { 1 }

        it 'returns partial custom rules with next page' do
          expect(page.rules.size).to eq(1)
          expect(page.rules.first).to eq(all_branches_rule)
          expect(page.has_next_page).to be true
          expect(page.end_cursor).to be_present
        end
      end
    end

    context 'with protected branches' do
      let!(:protected_branch_a) { create(:protected_branch, project: project, name: 'abranch') }
      let!(:protected_branch_b) { create(:protected_branch, project: project, name: 'bbranch') }
      let!(:protected_branch_c) { create(:protected_branch, project: project, name: 'gbranch') }

      describe 'first page' do
        context 'when limit is greater than total rules' do
          let(:limit) { 20 }

          it 'returns all custom rules and all protected branches' do
            expect(page.rules.size).to eq(4)
            expect(page.rules.first).to eq(all_branches_rule)
            expect(page.rules[3].protected_branch).to eq(protected_branch_c)
            expect(page.has_next_page).to be false
            expect(page.end_cursor).to be_nil
          end
        end

        context 'when limit equals custom rules count' do
          let(:limit) { 1 }

          it 'returns only custom rules with next page' do
            expect(page.rules.size).to eq(1)
            expect(page.rules.first).to eq(all_branches_rule)
            expect(page.has_next_page).to be true
            expect(page.end_cursor).to be_present
          end
        end

        context 'when limit is between custom rules and total rules' do
          let(:limit) { 2 }

          it 'returns custom rules and some protected branches' do
            expect(page.rules.size).to eq(2)
            expect(page.rules.first).to eq(all_branches_rule)
            expect(page.rules.last.protected_branch).to eq(protected_branch_a)
            expect(page.has_next_page).to be true
            expect(page.end_cursor).to be_present
          end
        end
      end

      describe 'after custom rule cursor' do
        let(:cursor) { encode_cursor(all_branches_rule.name) }

        context 'with single custom rule' do
          let(:limit) { 2 }

          it 'transitions to protected branches' do
            expect(page.rules.size).to eq(2)
            expect(page.rules.first.protected_branch).to eq(protected_branch_a)
            expect(page.rules.last.protected_branch).to eq(protected_branch_b)
            expect(page.has_next_page).to be true
          end
        end

        context 'with multiple custom rules' do
          let(:custom_rule_2) { Projects::AllBranchesRule.new(project) }
          let(:custom_rules) { [all_branches_rule, custom_rule_2] }
          let(:cursor) { encode_cursor(all_branches_rule.name) }
          let(:limit) { 2 }

          it 'returns next custom rule and protected branches' do
            expect(page.rules.size).to eq(2)
            expect(page.rules.first).to eq(custom_rule_2)
            expect(page.rules.last.protected_branch).to eq(protected_branch_a)
            expect(page.has_next_page).to be true
          end
        end
      end

      describe 'after protected branch cursor' do
        let(:cursor) { encode_cursor([protected_branch_a.name, protected_branch_a.id]) }
        let(:limit) { 2 }

        it 'returns next protected branches' do
          expect(page.rules.size).to eq(2)
          expect(page.rules.first.protected_branch).to eq(protected_branch_b)
          expect(page.rules.last.protected_branch).to eq(protected_branch_c)
          expect(page.has_next_page).to be false
        end

        context 'when on last page' do
          let(:cursor) { encode_cursor([protected_branch_b.name, protected_branch_b.id]) }
          let(:limit) { 20 }

          it 'returns remaining rules with no next page' do
            expect(page.rules.size).to eq(1)
            expect(page.rules.first.protected_branch).to eq(protected_branch_c)
            expect(page.has_next_page).to be false
            expect(page.end_cursor).to be_nil
          end
        end
      end
    end

    context 'with many protected branches' do
      before do
        ('a'..'x').each do |letter|
          create(:protected_branch, project: project, name: "branch-#{letter}")
        end
      end

      it 'paginates correctly through all pages' do
        first_page = finder.execute(after: nil, limit: 20)
        expect(first_page.rules.size).to eq(20)
        expect(first_page.has_next_page).to be true
        expect(first_page.rules.first).to eq(all_branches_rule)

        second_page = finder.execute(after: first_page.end_cursor, limit: 20)
        expect(second_page.rules.size).to eq(5)
        expect(second_page.has_next_page).to be false
        expect(second_page.end_cursor).to be_nil
      end

      it 'maintains correct order across pages' do
        first_page = finder.execute(after: nil, limit: 10)
        second_page = finder.execute(after: first_page.end_cursor, limit: 10)

        # Verify no duplicates
        all_rule_names = (first_page.rules + second_page.rules).map(&:name)
        expect(all_rule_names.uniq.size).to eq(all_rule_names.size)
      end
    end

    describe 'keyset pagination correctness' do
      context 'when alphabetical order differs from ID order' do
        let!(:branch_z) { create(:protected_branch, project: project, name: 'z-branch') }
        let!(:branch_a) { create(:protected_branch, project: project, name: 'a-branch') }
        let!(:branch_m) { create(:protected_branch, project: project, name: 'm-branch') }

        it 'orders by name alphabetically' do
          page = finder.execute(after: nil, limit: 20)

          expect(page.rules.map(&:name)).to eq(['All branches', 'a-branch', 'm-branch', 'z-branch'])
        end

        it 'paginates correctly with cursor' do
          cursor = encode_cursor([branch_a.name, branch_a.id])
          page = finder.execute(after: cursor, limit: 20)

          expect(page.rules.map(&:name)).to eq(%w[m-branch z-branch])
        end
      end
    end

    context 'for cursor edge cases' do
      let!(:protected_branch) { create(:protected_branch, project: project, name: 'main') }

      it 'raises error for invalid cursor' do
        expect { finder.execute(after: 'invalid-cursor', limit: 20) }
          .to raise_error(Gitlab::Graphql::Errors::ArgumentError, /Invalid cursor/)
      end

      it 'raises error for malformed base64 cursor' do
        expect { finder.execute(after: 'not-base64!!!', limit: 20) }
          .to raise_error(Gitlab::Graphql::Errors::ArgumentError, /Invalid cursor/)
      end

      it 'handles non-existent custom rule cursor' do
        cursor = encode_cursor('Non-existent rule')
        page = finder.execute(after: cursor, limit: 20)

        expect(page.rules.first.protected_branch).to eq(protected_branch)
      end

      it 'handles cursor at end of results' do
        cursor = encode_cursor([protected_branch.name, protected_branch.id])
        page = finder.execute(after: cursor, limit: 20)

        expect(page.rules).to be_empty
        expect(page.has_next_page).to be false
        expect(page.end_cursor).to be_nil
      end

      it 'handles special characters in branch names' do
        branch = create(:protected_branch, project: project, name: 'feature/test:123')
        cursor = encode_cursor([branch.name, branch.id])

        expect { finder.execute(after: cursor, limit: 20) }.not_to raise_error
      end
    end
  end

  def encode_cursor(value)
    return unless value

    cursor_value = value.is_a?(Array) ? value.to_json : { name: value }.to_json
    Base64.strict_encode64(cursor_value)
  end

  def decode_cursor(cursor)
    return unless cursor

    decoded = Base64.strict_decode64(cursor)
    parsed = Gitlab::Json.parse(decoded)

    parsed.is_a?(Array) ? parsed : parsed['name']
  rescue ArgumentError, JSON::ParserError => e
    raise Gitlab::Graphql::Errors::ArgumentError, "Invalid cursor: #{e.message}"
  end
end
