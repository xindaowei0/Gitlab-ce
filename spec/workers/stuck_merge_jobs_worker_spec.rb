# frozen_string_literal: true

require 'spec_helper'

RSpec.describe StuckMergeJobsWorker, feature_category: :code_review_workflow do
  describe 'perform' do
    let(:worker) { described_class.new }

    context 'merge job identified as completed' do
      it 'updates merge request to merged when locked but has merge_commit_sha' do
        allow(Gitlab::SidekiqStatus).to receive(:completed_jids).and_return(%w[123 456])
        mr_with_sha = create(:merge_request, :locked, merge_jid: '123', state: :locked, merge_commit_sha: 'foo-bar-baz')
        mr_without_sha = create(:merge_request, :locked, merge_jid: '123', state: :locked, merge_commit_sha: nil)

        worker.perform

        mr_with_sha.reload
        mr_without_sha.reload
        expect(mr_with_sha).to be_merged
        expect(mr_without_sha).to be_opened
        expect(mr_with_sha.merge_jid).to be_present
        expect(mr_without_sha.merge_jid).to be_nil
      end

      it 'updates merge request to opened when locked but has not been merged', :sidekiq_might_not_need_inline do
        allow(Gitlab::SidekiqStatus).to receive(:completed_jids).and_return(%w[123])
        merge_request = create(:merge_request, :locked, merge_jid: '123', state: :locked)
        pipeline = create(:ci_empty_pipeline, project: merge_request.project, ref: merge_request.source_branch, sha: merge_request.source_branch_sha)

        worker.perform

        merge_request.reload
        expect(merge_request).to be_opened
        expect(merge_request.head_pipeline).to eq(pipeline)
      end

      it 'logs updated stuck merge job ids and errored MRs' do
        allow(Gitlab::SidekiqStatus).to receive(:completed_jids).and_return(%w[123 456 789])

        create(:merge_request, :locked, merge_jid: '123')
        create(:merge_request, :locked, merge_jid: '456')

        broken_mr = create(:merge_request, :locked, merge_jid: '789')
        broken_mr.update_attribute(:title, '')

        expect(Gitlab::AppLogger).to receive(:info)
          .with('Updated state of locked merge jobs. JIDs: 123, 456, 789')

        expect(Gitlab::AppLogger).to receive(:info)
          .with("Errors:\nTitle can't be blank - IDS: 789|#{broken_mr.id}\n")

        worker.perform
      end
    end

    context 'merge job not identified as completed' do
      it 'does not change merge request state when job is not completed yet' do
        allow(Gitlab::SidekiqStatus).to receive(:completed_jids).and_return([])

        merge_request = create(:merge_request, :locked, merge_jid: '123')

        expect { worker.perform }.not_to change { merge_request.reload.state }.from('locked')
      end
    end

    context 'when MR has no merge_jid' do
      let(:merge_request) { create(:merge_request, :locked, state: :locked, merge_jid: nil) }

      it 'unlocks the MR' do
        expect { worker.perform }
          .to change { merge_request.reload.state }
          .from('locked')
          .to('opened')
      end

      it 'logs updated stuck merge job ids and errored MRs' do
        mr_1 = create(:merge_request, :locked, merge_jid: nil)
        mr_2 = create(:merge_request, :locked, merge_jid: nil)

        broken_mr = create(:merge_request, :locked, merge_jid: nil)
        broken_mr.update_attribute(:title, '')

        expect(Gitlab::AppLogger).to receive(:info)
          .with("Updated state of locked MRs without JIDs. IDs: #{mr_1.id}, #{mr_2.id}, #{broken_mr.id}")

        expect(Gitlab::AppLogger).to receive(:info)
          .with("Errors:\nTitle can't be blank - IDS: #{broken_mr.id}\n")

        worker.perform
      end

      context 'when unstick_locked_mrs_without_merge_jid feature flag is disabled' do
        before do
          stub_feature_flags(unstick_locked_mrs_without_merge_jid: false)
        end

        it 'does not do anything' do
          expect { worker.perform }
            .not_to change { merge_request.reload.state }
            .from('locked')
        end
      end

      context 'when there is merge exclusive lease' do
        before do
          merge_request.merge_exclusive_lease.try_obtain
        end

        it 'does not do anything' do
          expect { worker.perform }
            .not_to change { merge_request.reload.state }
            .from('locked')
        end
      end

      context 'when MR changes were merged' do
        shared_examples_for 'unsticks merged MR' do
          it 'marks the MR as merged' do
            expect { worker.perform }
              .to change { merge_request.reload.state }
              .from('locked')
              .to('merged')
          end

          context 'when there is merge exclusive lease' do
            before do
              merge_request.merge_exclusive_lease.try_obtain
            end

            it 'does not do anything' do
              expect { worker.perform }
                .not_to change { merge_request.reload.state }
                .from('locked')
            end
          end
        end

        context 'when merged_commit_sha is set' do
          before do
            merge_request.update!(merged_commit_sha: 'abc123')
          end

          it_behaves_like 'unsticks merged MR'
        end

        context 'when only merge_commit_sha is set' do
          before do
            merge_request.update!(merge_commit_sha: 'abc123')
          end

          it_behaves_like 'unsticks merged MR'
        end

        context 'when merged_commit_sha and merge_commit_sha is not set' do
          context 'but source_branch_sha is nil' do
            before do
              allow_next_found_instance_of(MergeRequest) do |mr|
                allow(mr).to receive(:source_branch_sha).and_return(nil)
              end
            end

            it 'unlocks the MR' do
              expect { worker.perform }
                .to change { merge_request.reload.state }
                .from('locked')
                .to('opened')
            end
          end

          context 'but target_branch_sha is nil' do
            before do
              allow_next_found_instance_of(MergeRequest) do |mr|
                allow(mr).to receive(:target_branch_sha).and_return(nil)
              end
            end

            it 'unlocks the MR' do
              expect { worker.perform }
                .to change { merge_request.reload.state }
                .from('locked')
                .to('opened')
            end
          end

          context 'but MR has no diffs anymore' do
            before do
              allow_next_found_instance_of(MergeRequest) do |mr|
                allow(mr).to receive(:has_diffs?).and_return(false)
              end
            end

            it_behaves_like 'unsticks merged MR'
          end
        end
      end
    end
  end
end
