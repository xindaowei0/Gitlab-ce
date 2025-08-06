# frozen_string_literal: true

require 'spec_helper'
require 'gitlab/housekeeper/runner'
require 'rspec/parameterized'

# rubocop:disable RSpec/MultipleMemoizedHelpers -- there are lots of parameters at play
RSpec.describe ::Gitlab::Housekeeper::Runner do
  let(:fake_keep) { instance_double(Class) }

  let(:change1) do
    create_change(
      identifiers: %w[the identifier for the first change],
      title: "The title of MR1"
    )
  end

  let(:change2) do
    create_change(
      identifiers: %w[the identifier for the second change],
      title: "The title of MR2"
    )
  end

  let(:change3) do
    create_change(
      identifiers: %w[the identifier for the third change],
      title: "The title of MR3"
    )
  end

  before do
    fake_keep_instance = instance_double(::Gitlab::Housekeeper::Keep)
    allow(fake_keep).to receive(:new).and_return(fake_keep_instance)

    allow(fake_keep_instance).to receive(:each_change)
      .and_yield(change1)
      .and_yield(change2)
      .and_yield(change3)

    allow(fake_keep_instance).to receive(:make_change) do |change|
      change
    end
  end

  describe '#run' do
    let(:git) { instance_double(::Gitlab::Housekeeper::Git) }
    let(:gitlab_client) { instance_double(::Gitlab::Housekeeper::GitlabClient) }
    let(:substitutor) { instance_double(::Gitlab::Housekeeper::Substitutor) }

    before do
      stub_env('HOUSEKEEPER_FORK_PROJECT_ID', '123')
      stub_env('HOUSEKEEPER_TARGET_PROJECT_ID', '456')

      allow(::Gitlab::Housekeeper::Git).to receive(:new)
        .and_return(git)
      allow(git).to receive(:with_clean_state)
        .and_yield

      allow(git).to receive(:create_branch).with(change1)
        .and_return('the-identifier-for-the-first-change')
      allow(git).to receive(:in_branch).with('the-identifier-for-the-first-change')
        .and_yield
      allow(git).to receive(:create_commit).with(change1)

      allow(git).to receive(:create_branch).with(change2)
        .and_return('the-identifier-for-the-second-change')
      allow(git).to receive(:in_branch).with('the-identifier-for-the-second-change')
        .and_yield
      allow(git).to receive(:create_commit).with(change2)
      allow(git).to receive(:push)

      allow(::Gitlab::Housekeeper::GitlabClient).to receive(:new)
        .and_return(gitlab_client)

      allow(gitlab_client).to receive(:get_existing_merge_request)
        .and_return(nil)

      allow(gitlab_client).to receive(:non_housekeeper_changes)
        .and_return([])

      allow(gitlab_client).to receive(:closed_merge_request_exists?)
        .and_return(false)

      allow(::Gitlab::Housekeeper::Shell).to receive(:execute)
    end

    it 'loops over the keeps and creates MRs limited by max_mrs' do
      # Branches get created
      expect(git).to receive(:create_branch).with(change1)
        .and_return('the-identifier-for-the-first-change')
      expect(git).to receive(:create_commit).with(change1)

      expect(git).to receive(:create_branch).with(change2)
        .and_return('the-identifier-for-the-second-change')
      expect(git).to receive(:create_commit).with(change2)

      expect(::Gitlab::Housekeeper::Substitutor).to receive(:perform).with(change1)
      expect(::Gitlab::Housekeeper::Substitutor).to receive(:perform).with(change2)

      # Branches get shown and pushed
      expect(::Gitlab::Housekeeper::Shell).to receive(:execute)
        .with('git', '--no-pager', 'diff', '--color=always', 'master',
          'the-identifier-for-the-first-change', '--', 'change1.txt', 'change2.txt')
      expect(git).to receive(:push)
        .with('the-identifier-for-the-first-change', change1.push_options)
      expect(::Gitlab::Housekeeper::Shell).to receive(:execute)
        .with('git', '--no-pager', 'diff', '--color=always', 'master',
          'the-identifier-for-the-second-change', '--', 'change1.txt', 'change2.txt')
      expect(git).to receive(:push)
        .with('the-identifier-for-the-second-change', change2.push_options)

      # Merge requests get created
      expect(gitlab_client).to receive(:create_or_update_merge_request)
        .with(
          change: change1,
          source_project_id: '123',
          source_branch: 'the-identifier-for-the-first-change',
          target_branch: 'master',
          target_project_id: '456'
        ).twice.and_return({ 'web_url' => 'https://example.com' })
      expect(gitlab_client).to receive(:create_or_update_merge_request)
        .with(
          change: change2,
          source_project_id: '123',
          source_branch: 'the-identifier-for-the-second-change',
          target_branch: 'master',
          target_project_id: '456'
        ).twice.and_return({ 'web_url' => 'https://example.com' })

      described_class.new(max_mrs: 2, keeps: [fake_keep]).run

      # It sets the keep_class for the change
      expect(change1.keep_class).to eq(fake_keep)
      expect(change2.keep_class).to eq(fake_keep)
    end

    context 'when given target_branch' do
      it 'branches from that target branch' do
        # Branches get created
        expect(::Gitlab::Housekeeper::Git).to receive(:new)
          .with(logger: anything, branch_from: 'the-target-branch')
          .and_return(git)

        # Branches get shown and pushed
        expect(::Gitlab::Housekeeper::Shell).to receive(:execute)
          .with('git', '--no-pager', 'diff', '--color=always', 'the-target-branch',
            'the-identifier-for-the-first-change', '--', 'change1.txt', 'change2.txt')

        # Merge requests get created
        expect(gitlab_client).to receive(:create_or_update_merge_request)
          .with(
            change: change1,
            source_project_id: '123',
            source_branch: 'the-identifier-for-the-first-change',
            target_branch: 'the-target-branch',
            target_project_id: '456'
          ).twice.and_return({ 'web_url' => 'https://example.com' })

        described_class.new(max_mrs: 1, keeps: [fake_keep], target_branch: 'the-target-branch').run
      end
    end

    context 'when given filter_identifiers' do
      it 'skips a change that does not match the filter_identifiers' do
        # Only change2 should pass the filter and get branches/commits created
        expect(git).to receive(:create_branch).with(change2)
          .and_return('the-identifier-for-the-second-change')
        allow(git).to receive(:in_branch).with('the-identifier-for-the-second-change')
          .and_yield
        expect(git).to receive(:create_commit).with(change2)

        # change1 and change3 are filtered out, so they won't get branches/commits
        expect(git).to receive(:create_branch).with(change1)
          .and_return('the-identifier-for-the-first-change')
        expect(git).to receive(:create_branch).with(change3)
          .and_return('the-identifier-for-the-third-change')

        # No commits expected for filtered changes
        expect(git).not_to receive(:create_commit).with(change1)
        expect(git).not_to receive(:create_commit).with(change3)

        expect(::Gitlab::Housekeeper::Substitutor).to receive(:perform).with(change2)

        # Branches get shown and pushed
        expect(::Gitlab::Housekeeper::Shell).to receive(:execute)
          .with('git', '--no-pager', 'diff', '--color=always', 'master',
            'the-identifier-for-the-second-change', '--', 'change1.txt', 'change2.txt')
        expect(git).to receive(:push)
          .with('the-identifier-for-the-second-change', change2.push_options)

        # Merge requests get created
        expect(gitlab_client).to receive(:create_or_update_merge_request)
          .with(
            change: change2,
            source_project_id: '123',
            source_branch: 'the-identifier-for-the-second-change',
            target_branch: 'master',
            target_project_id: '456'
          ).twice.and_return({ 'web_url' => 'https://example.com' })

        described_class.new(max_mrs: 2, keeps: [fake_keep], filter_identifiers: [/second/]).run
      end
    end

    context 'on dry run' do
      context 'for completion message' do
        it 'prints the expected message' do
          expect do
            described_class.new(max_mrs: 1, keeps: [fake_keep], dry_run: true).run
          end.to output(/Dry run complete. Housekeeper would have created 1 MR on an actual run./).to_stdout
        end
      end
    end
  end

  describe '#housekeeper_fork_project_id' do
    before do
      stub_env('HOUSEKEEPER_FORK_PROJECT_ID', nil)
      stub_env('HOUSEKEEPER_TARGET_PROJECT_ID', '456')
    end

    context 'when HOUSEKEEPER_FORK_PROJECT_ID env var is set' do
      before do
        stub_env('HOUSEKEEPER_FORK_PROJECT_ID', '123')
      end

      it 'gets its value from the env var' do
        expect(described_class.new.housekeeper_fork_project_id).to eq('123')
      end
    end

    it 'defaults to HOUSEKEEPER_TARGET_PROJECT_ID env var' do
      expect(described_class.new.housekeeper_fork_project_id).to eq('456')
    end
  end

  describe '.should_push_code?' do
    using RSpec::Parameterized::TableSyntax

    # rubocop:disable Lint/BinaryOperatorWithIdenticalOperands -- false positive rspec table syntax not binary operator
    where(:already_approved, :push_when_approved, :code_update_required, :expected_result) do
      true  | false | true  | false
      true  | false | false | false
      true  | true  | true  | true
      true  | true  | false | false
      false | true  | true  | true
      false | true  | false | false
    end
    # rubocop:enable Lint/BinaryOperatorWithIdenticalOperands

    with_them do
      it "determines if we should push" do
        change = instance_double(::Gitlab::Housekeeper::Change)

        allow(change).to receive(:already_approved?).and_return(already_approved)
        allow(change).to receive(:update_required?).with(:code).and_return(code_update_required)

        result = described_class.should_push_code?(change, push_when_approved)
        expect(result).to eq(expected_result)
      end
    end

    context 'when a closed merge request exists' do
      let(:closed_mr_change) { create_change(identifiers: ['closed-mr-branch']) }
      let(:fake_keep_with_closed_mr) { instance_double(Class) }
      let(:closed_mr_git) { instance_double(::Gitlab::Housekeeper::Git) }
      let(:closed_mr_gitlab_client) { instance_double(::Gitlab::Housekeeper::GitlabClient) }

      before do
        stub_env('HOUSEKEEPER_FORK_PROJECT_ID', '123')
        stub_env('HOUSEKEEPER_TARGET_PROJECT_ID', '456')

        fake_keep_instance = instance_double(::Gitlab::Housekeeper::Keep)
        allow(fake_keep_with_closed_mr).to receive(:new).and_return(fake_keep_instance)
        allow(fake_keep_instance).to receive(:each_change).and_yield(closed_mr_change)

        allow(::Gitlab::Housekeeper::Git).to receive(:new).and_return(closed_mr_git)
        allow(::Gitlab::Housekeeper::GitlabClient).to receive(:new).and_return(closed_mr_gitlab_client)
        allow(closed_mr_git).to receive(:with_clean_state).and_yield
        allow(closed_mr_git).to receive(:create_branch).with(closed_mr_change).and_return('closed-mr-branch')
        allow(closed_mr_git).to receive(:in_branch).and_yield
        allow(closed_mr_git).to receive(:create_commit)
        allow(closed_mr_gitlab_client).to receive(:closed_merge_request_exists?)
          .with(
            source_project_id: '123',
            source_branch: 'closed-mr-branch',
            target_branch: 'master',
            target_project_id: '456'
          ).and_return(true)
      end

      it 'skips the change when a closed MR exists' do
        expect(closed_mr_gitlab_client).not_to receive(:get_existing_merge_request)
        expect(closed_mr_gitlab_client).not_to receive(:create_or_update_merge_request)
        expect(closed_mr_git).not_to receive(:push)

        described_class.new(max_mrs: 1, keeps: [fake_keep_with_closed_mr]).run
      end

      it 'logs the skip message' do
        logger = instance_double(::Gitlab::Housekeeper::Logger)
        allow(::Gitlab::Housekeeper::Logger).to receive(:new).and_return(logger)
        allow(logger).to receive(:puts)

        expect(logger).to receive(:puts)
          .with('Skipping change: ["closed-mr-branch"] as we have closed an MR for this branch closed-mr-branch')

        described_class.new(max_mrs: 1, keeps: [fake_keep_with_closed_mr]).run
      end
    end
  end

  describe 'make_change integration' do
    let(:git) { instance_double(::Gitlab::Housekeeper::Git) }
    let(:gitlab_client) { instance_double(::Gitlab::Housekeeper::GitlabClient) }
    let(:test_change) { create_change(identifiers: ['test-change']) }
    let(:test_keep) { instance_double(Class) }
    let(:test_keep_instance) { instance_double(::Gitlab::Housekeeper::Keep) }

    before do
      stub_env('HOUSEKEEPER_FORK_PROJECT_ID', '123')
      stub_env('HOUSEKEEPER_TARGET_PROJECT_ID', '456')

      allow(test_keep).to receive(:new).and_return(test_keep_instance)
      allow(test_keep_instance).to receive(:each_change).and_yield(test_change)

      allow(::Gitlab::Housekeeper::Git).to receive(:new).and_return(git)
      allow(git).to receive(:with_clean_state).and_yield
      allow(git).to receive(:create_branch).with(test_change).and_return('test-change-branch')
      allow(git).to receive(:in_branch).and_yield
      allow(git).to receive(:create_commit)
      allow(git).to receive(:push)

      allow(::Gitlab::Housekeeper::GitlabClient).to receive(:new).and_return(gitlab_client)
      allow(gitlab_client).to receive(:get_existing_merge_request).and_return(nil)
      allow(gitlab_client).to receive(:non_housekeeper_changes).and_return([])
      allow(gitlab_client).to receive(:closed_merge_request_exists?).and_return(false)
      allow(gitlab_client).to receive(:create_or_update_merge_request)
        .and_return({ 'web_url' => 'https://example.com' })

      allow(::Gitlab::Housekeeper::Substitutor).to receive(:perform)
      allow(::Gitlab::Housekeeper::Shell).to receive(:execute)
    end

    context 'when make_change returns nil' do
      it 'skips the change and does not create MR' do
        allow(test_keep_instance).to receive(:make_change).and_return(nil)

        expect(gitlab_client).not_to receive(:create_or_update_merge_request)
        expect(git).not_to receive(:push)
        expect(git).not_to receive(:create_commit)

        described_class.new(max_mrs: 1, keeps: [test_keep]).run
      end

      it 'logs that no changes were made' do
        allow(test_keep_instance).to receive(:make_change).and_return(nil)

        expect do
          described_class.new(max_mrs: 1, keeps: [test_keep]).run
        end.to output(/Housekeeper created 0 MRs/).to_stdout
      end
    end

    context 'when make_change modifies the change object' do
      let(:modified_change) do
        test_change.tap do |change|
          change.title = 'Modified Title'
          change.changed_files = ['modified_file.rb']
        end
      end

      it 'uses the modified change for commit and MR creation' do
        allow(test_keep_instance).to receive(:make_change).and_return(modified_change)

        expect(git).to receive(:create_commit).with(modified_change)
        expect(gitlab_client).to receive(:create_or_update_merge_request)
          .with(hash_including(change: modified_change))
          .twice.and_return({ 'web_url' => 'https://example.com' })

        described_class.new(max_mrs: 1, keeps: [test_keep]).run
      end
    end

    context 'when make_change raises an error' do
      it 'propagates the error and stops processing' do
        allow(test_keep_instance).to receive(:make_change).and_raise(StandardError, 'Make change failed')

        expect do
          described_class.new(max_mrs: 1, keeps: [test_keep]).run
        end.to raise_error(StandardError, 'Make change failed')
      end
    end

    context 'when change has context from each_change' do
      let(:change_with_context) do
        test_change.tap do |change|
          change.context = { custom_data: 'test_value', file_count: 3 }
        end
      end

      it 'passes context to make_change method' do
        allow(test_keep_instance).to receive(:each_change).and_yield(change_with_context)

        expect(test_keep_instance).to receive(:make_change) do |change|
          expect(change.context[:custom_data]).to eq('test_value')
          expect(change.context[:file_count]).to eq(3)
          change
        end

        described_class.new(max_mrs: 1, keeps: [test_keep]).run
      end
    end

    context 'when change is aborted in make_change' do
      it 'creates commit but skips MR creation' do
        aborted_change = test_change.tap(&:abort!)
        allow(test_keep_instance).to receive(:make_change).and_return(aborted_change)

        expect(git).to receive(:create_commit).with(aborted_change)
        expect(gitlab_client).not_to receive(:create_or_update_merge_request)
        expect(git).not_to receive(:push)

        expect do
          described_class.new(max_mrs: 1, keeps: [test_keep]).run
        end.to output(/Skipping change as it is marked aborted/).to_stdout
      end
    end

    context 'with multiple changes from same keep' do
      let(:change_1) { create_change(identifiers: ['change-1']) }
      let(:change_2) { create_change(identifiers: ['change-2']) }
      let(:change_3) { create_change(identifiers: ['change-3']) }

      before do
        allow(test_keep_instance).to receive(:each_change)
          .and_yield(change_1)
          .and_yield(change_2)
          .and_yield(change_3)

        allow(git).to receive(:create_branch).with(change_1).and_return('change-1-branch')
        allow(git).to receive(:create_branch).with(change_2).and_return('change-2-branch')
        allow(git).to receive(:create_branch).with(change_3).and_return('change-3-branch')
      end

      it 'processes all changes when make_change returns valid changes' do
        allow(test_keep_instance).to receive(:make_change) do |change|
          change
        end

        expect(test_keep_instance).to receive(:make_change).exactly(3).times
        expect(gitlab_client).to receive(:create_or_update_merge_request).exactly(6).times

        described_class.new(max_mrs: 5, keeps: [test_keep]).run
      end

      it 'skips nil changes but processes valid ones' do
        allow(test_keep_instance).to receive(:make_change) do |change|
          # Return nil for change_1, valid for others
          change.identifiers.include?('change-1') ? nil : change
        end

        expect(test_keep_instance).to receive(:make_change).exactly(3).times
        expect(gitlab_client).to receive(:create_or_update_merge_request).exactly(4).times # 2 changes * 2 calls each

        described_class.new(max_mrs: 5, keeps: [test_keep]).run
      end

      it 'respects max_mrs limit with make_change processing' do
        allow(test_keep_instance).to receive(:make_change) do |change|
          change
        end

        expect(test_keep_instance).to receive(:make_change).twice # Limited by max_mrs
        expect(gitlab_client).to receive(:create_or_update_merge_request).exactly(4).times # 2 changes * 2 calls each

        described_class.new(max_mrs: 2, keeps: [test_keep]).run
      end
    end

    context 'when make_change updates change files after processing' do
      it 'uses updated file list for commits and diffs' do
        modified_change = test_change.dup
        modified_change.changed_files = ['updated_file1.rb', 'updated_file2.rb']

        allow(test_keep_instance).to receive(:make_change).and_return(modified_change)

        expect(::Gitlab::Housekeeper::Shell).to receive(:execute)
          .with('git', '--no-pager', 'diff', '--color=always', 'master',
            'test-change-branch', '--', 'updated_file1.rb', 'updated_file2.rb')

        described_class.new(max_mrs: 1, keeps: [test_keep]).run
      end
    end

    context 'when keep_class is set by runner' do
      it 'sets keep_class before calling make_change' do
        expect(test_keep_instance).to receive(:make_change) do |change|
          expect(change.keep_class).to eq(test_keep)
          change
        end

        described_class.new(max_mrs: 1, keeps: [test_keep]).run
      end
    end
  end
end
# rubocop:enable RSpec/MultipleMemoizedHelpers
