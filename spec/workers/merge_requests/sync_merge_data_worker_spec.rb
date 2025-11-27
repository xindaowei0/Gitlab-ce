# frozen_string_literal: true

require 'spec_helper'

RSpec.describe MergeRequests::SyncMergeDataWorker, feature_category: :code_review_workflow do
  let_it_be(:user) { create(:user) }
  let_it_be(:project) { create(:project, :repository) }
  let(:merge_request) { create(:merge_request, source_project: project, target_project: project) }
  let(:merge_data) { merge_request.merge_data }

  let(:worker) { described_class.new }

  describe '#perform' do
    subject(:perform) { worker.perform(merge_request.id) }

    it_behaves_like 'an idempotent worker' do
      let(:job_args) { [merge_request.id] }
    end

    shared_examples_for 'syncs merge_data' do
      before do
        merge_request.update_columns(
          merge_status: 'preparing',
          merge_params: { 'commit_message' => 'Custom commit message' },
          merge_error: 'Some error',
          merge_user_id: user.id,
          merge_jid: 'job123',
          merge_commit_sha: 'abc111',
          merged_commit_sha: 'abc112',
          merge_ref_sha: 'abc113',
          squash_commit_sha: 'abc114',
          in_progress_merge_commit_sha: nil,
          auto_merge_enabled: true,
          squash: true
        )
      end

      it 'correctly syncs merge_data attributes' do
        perform
        merge_data.reload

        expect(merge_data).to have_attributes(
          merge_status: 'preparing',
          merge_params: { 'commit_message' => 'Custom commit message' },
          merge_error: 'Some error',
          merge_user_id: user.id,
          merge_jid: 'job123',
          merge_commit_sha: 'abc111',
          merged_commit_sha: 'abc112',
          merge_ref_sha: 'abc113',
          squash_commit_sha: 'abc114',
          in_progress_merge_commit_sha: nil,
          auto_merge_enabled: true,
          squash: true
        )
      end
    end

    context 'when merge_request exists' do
      context 'when merge_data exists' do
        it_behaves_like 'syncs merge_data'

        it 'updates existing merge_data if it already exists' do
          merge_data.update_column(:merge_error, 'Old error')
          merge_request.update_column(:merge_error, 'New error')

          expect { perform }
            .to change { merge_data.reload.merge_error }
            .from('Old error').to('New error')
        end
      end

      context 'when merge_data does not exist' do
        before do
          merge_data.destroy!
          merge_request.reload
        end

        it 'ensures merge_data exists' do
          expect { perform }
            .to change { merge_request.reload.merge_data }
            .from(nil).to(an_instance_of(MergeRequests::MergeData))
        end

        it_behaves_like 'syncs merge_data'
      end
    end

    context 'when merge_request does not exist' do
      subject(:perform) { worker.perform('invalid') }

      it 'does not raise an error' do
        expect { perform }.not_to raise_error
      end

      it 'does not create any merge_data' do
        expect { perform }.not_to change { MergeRequests::MergeData.count }
      end
    end
  end
end
