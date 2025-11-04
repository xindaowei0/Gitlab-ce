# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Ci::FixDuplicatePipelineIidsService, feature_category: :continuous_integration do
  let_it_be(:project) { create(:project) }
  let_it_be(:pipeline_on_p100) { create(:ci_pipeline, project: project, partition_id: 100) }

  let_it_be(:pipeline_on_p101) do
    create(:ci_pipeline, project: project, partition_id: 101, iid: pipeline_on_p100.iid + 1)
  end

  let_it_be_with_reload(:pipeline_on_p101_with_dup_iid) do
    create(:ci_pipeline, project: project, partition_id: 101, iid: pipeline_on_p100.iid)
  end

  let_it_be_with_reload(:pipeline_on_p102_with_dup_iid) do
    create(:ci_pipeline, project: project, partition_id: 102, iid: pipeline_on_p100.iid)
  end

  let(:execute) { described_class.new(project.id, iid).execute }

  describe '#execute' do
    context 'when the iid is a duplicate across partitions' do
      let(:iid) { pipeline_on_p102_with_dup_iid.iid }

      it 'flushes the InternalId record' do
        expect(InternalId).to receive(:flush_records!)
          .with(project_id: project.id, usage: :ci_pipelines).once
          .and_call_original

        execute
      end

      it 'updates only the latest duplicate-iid pipelines with a new unique iid' do
        expect { execute }
          .to not_change { pipeline_on_p100.reload.iid }
          .and change { pipeline_on_p101_with_dup_iid.reload.iid }
          .and change { pipeline_on_p102_with_dup_iid.reload.iid }

        # All duplicate iids are fixed by this point, so we just verify uniqueness
        current_iids = Ci::Pipeline.for_project(project).pluck(:iid)
        expect(current_iids).to match_array(current_iids.uniq)
      end

      it 'returns a success response' do
        expect(execute).to be_success
        expect(execute.message).to eq("Found 2 pipelines with duplicate iid `#{iid}`")
        expect(execute.payload).to eq({
          project_id: project.id,
          pipeline_id_to_new_iid: {
            pipeline_on_p100.id.to_s => pipeline_on_p100.iid,
            pipeline_on_p101_with_dup_iid.id.to_s => pipeline_on_p101_with_dup_iid.reload.iid,
            pipeline_on_p102_with_dup_iid.id.to_s => pipeline_on_p102_with_dup_iid.reload.iid
          }
        })
      end

      it 'does not cause N+1 project queries' do
        recorder = ActiveRecord::QueryRecorder.new { execute }

        expect(recorder).not_to exceed_query_limit(1).for_query(/SELECT "projects"."id"/)
      end
    end

    context 'when the iid is not a duplicate across partitions' do
      let(:iid) { pipeline_on_p101.iid }

      it 'returns a success response without a message' do
        expect(execute).to be_success
        expect(execute.message).to be_nil
      end
    end
  end
end
