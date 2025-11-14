# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Ci::DestroyOldPipelinesService, :freeze_time, :clean_gitlab_redis_shared_state, feature_category: :continuous_integration do
  let_it_be_with_reload(:project) { create(:project, ci_delete_pipelines_in_seconds: 2.weeks.to_i) }
  let_it_be(:ancient_pipelines) do
    described_class::STATUSES.flatten.map do |status|
      create(:ci_pipeline, project: project, created_at: 1.year.ago, locked: :unlocked, status: status)
    end
  end

  let_it_be(:old_pipelines) do
    described_class::STATUSES.flatten.map do |status|
      create(:ci_pipeline, project: project, created_at: 1.month.ago, locked: :unlocked, status: status)
    end
  end

  let_it_be(:new_pipelines) do
    described_class::STATUSES.flatten.map do |status|
      create(:ci_pipeline, project: project, created_at: 1.week.ago, locked: :unlocked, status: status)
    end
  end

  let(:service) { described_class.new(project: project) }

  subject(:execute) { service.execute }

  describe 'private methods' do
    describe '#deletion_cutoff_time' do
      it 'returns the same memoized time value across multiple calls' do
        time_ago = service.send(:deletion_cutoff_time)
        expect(service.send(:deletion_cutoff_time)).to eq(time_ago)
      end

      it 'calculates the cutoff time based on the project ci_delete_pipelines_in_seconds setting' do
        expected_time = project.ci_delete_pipelines_in_seconds.seconds.ago
        actual_time = service.send(:deletion_cutoff_time)

        expect(actual_time).to be_like_time(expected_time)
      end
    end

    describe '#cache_key' do
      it 'returns the status name as the cache key for completed statuses' do
        expect(service.send(:cache_key, 'success')).to eq('success')
        expect(service.send(:cache_key, 'failed')).to eq('failed')
        expect(service.send(:cache_key, 'canceled')).to eq('canceled')
        expect(service.send(:cache_key, 'skipped')).to eq('skipped')
        expect(service.send(:cache_key, 'manual')).to eq('manual')
      end

      it 'returns "other" as the cache key for all non-completed statuses' do
        expect(service.send(
          :cache_key,
          %w[created waiting_for_resource preparing waiting_for_callback pending running canceling
            scheduled]
        )).to eq('other')
      end
    end

    describe '#pipelines_scope' do
      subject(:pipelines_scope) { service.send(:pipelines_scope, status: 'success', created_after: created_after) }

      let(:success_ancient) { ancient_pipelines.find { |p| p.status == 'success' } }
      let(:success_old) { old_pipelines.find { |p| p.status == 'success' } }
      let(:success_new) { new_pipelines.find { |p| p.status == 'success' } }

      context 'with nil created_after' do
        let(:created_after) { nil }

        it 'returns pipelines matching the specified status and created before the configured cutoff time' do
          is_expected.to include(success_ancient, success_old)
          is_expected.not_to include(success_new)
        end
      end

      context 'with created_after' do
        let(:created_after) { 6.months.ago }

        it 'applies an additional created_at lower bound filter when created_after parameter is provided' do
          expect(pipelines_scope.to_sql).to include('"created_at" >=')
          is_expected.to include(success_old)
          is_expected.not_to include(success_ancient, success_new)
        end
      end
    end
  end

  describe 'service response' do
    it 'returns success with pipelines and re_enqueue in payload' do
      result = execute

      expect(result).to be_success
      expect(result.payload).to include(:pipelines, :re_enqueue)
    end

    context 'when all pipelines are processed in a single execution' do
      it 'sets re_enqueue to false when all work is complete' do
        result = execute

        expect(result.payload[:re_enqueue]).to be(false)
        expect(result.payload[:pipelines].count).to eq(2 * described_class::STATUSES.flatten.count)
      end
    end

    context 'when batch size limits the number of pipelines processed' do
      before do
        stub_const("#{described_class}::BATCH_SIZE", 10)
      end

      it 'sets re_enqueue to true when a full batch is processed for any status' do
        result = execute

        expect(result.payload[:re_enqueue]).to be(true)
        # processes 2 * each completed statuses and 10 * non-completed statuses together
        expect(result.payload[:pipelines].count)
          .to eq((2 * Ci::Pipeline::COMPLETED_WITH_MANUAL_STATUSES.size) + 10)
      end

      it 'sets re_enqueue to true on subsequent executions until all pipelines are processed' do
        # First execution - processes first batch
        first_result = service.execute
        expect(first_result.payload[:re_enqueue]).to be(true)

        # Second execution - processes remaining pipelines
        second_result = described_class.new(project: project).execute
        expect(second_result.payload[:re_enqueue]).to be(false)

        # Third execution - no more pipelines to process
        third_result = described_class.new(project: project).execute
        expect(third_result.payload[:re_enqueue]).to be(false)
        expect(third_result.payload[:pipelines]).to be_empty
      end
    end

    context 'when some statuses need continuation but others are complete' do
      before do
        stub_const("#{described_class}::BATCH_SIZE", 1)
      end

      it 'sets re_enqueue to true when any status has more work remaining' do
        # Should process 1 pipeline per status (hitting batch limit for all)
        # Since batch size is 1, and we have 2 pipelines per status (ancient + old),
        # all statuses will need re-enqueuing
        expect(execute.payload[:re_enqueue]).to be(true)
        expect(execute.payload[:pipelines].count).to eq(described_class::STATUSES.count)

        # Verify pipelines still remain to be processed
        remaining_pipelines = project.all_pipelines.where(created_at: ...2.weeks.ago).count
        expect(remaining_pipelines).to be > 0
      end
    end

    context 'when all cached timestamps exceed the cutoff time' do
      let(:cache_value) do
        described_class::CACHE_KEYS_BY_STATUSES.to_h do |_k, v|
          [v, 1.week.ago]
        end
      end

      before do
        write_cache(project, cache_value)
      end

      it 'sets re_enqueue to false when no statuses need processing' do
        result = execute

        expect(result.payload[:re_enqueue]).to be(false)
        expect(result.payload[:pipelines]).to be_empty
      end
    end

    context 'when some statuses are already past cutoff but others need processing' do
      let(:cache_value) do
        described_class::CACHE_KEYS_BY_STATUSES.to_h do |k, v|
          if k == 'success'
            [v, 1.week.ago] # Already processed
          else
            [v, 1.year.ago - 2.days] # Needs processing
          end
        end
      end

      before do
        write_cache(project, cache_value)
        stub_const("#{described_class}::BATCH_SIZE", 1)
      end

      it 'sets re_enqueue to true when any incomplete status needs continuation' do
        result = execute

        expect(result.payload[:re_enqueue]).to be(true)
        # Success status should be skipped entirely
        expect(result.payload[:pipelines].map(&:status)).not_to include('success')
      end
    end

    context 'when filtered pipelines result in empty batch at cutoff boundary' do
      before do
        # Lock all ancient and old pipelines
        ::Ci::Pipeline.where(id: (ancient_pipelines + old_pipelines).map(&:id))
                      .update_all(locked: :artifacts_locked)
        stub_const("#{described_class}::BATCH_SIZE", 2)
      end

      it 'sets re_enqueue to false when processing reaches cutoff with no destroyable pipelines' do
        result = execute

        expect(result.payload[:pipelines]).to be_empty
        expect(result.payload[:re_enqueue]).to be(false)

        expect(read_cache(project).values).to all(be_like_time(old_pipelines.last.created_at))
      end
    end
  end

  shared_examples 'destroy old pipelines' do
    it 'deletes all pipelines older than the configured retention period across all statuses' do
      expect { execute }.to change { project.all_pipelines.count }.by(-2 * described_class::STATUSES.flatten.count)
    end

    context 'when destroyable pipelines are found within the first batch of results' do
      before do
        stub_const("#{described_class}::BATCH_SIZE", 2)
      end

      it 'deletes the first batch of pipelines and updates the cache with their most recent timestamp' do
        # the reason for not using flatten is except completed status, all other statuses is queried in the same query
        # in batches, the first 2 will be deleted in those statuses altogether
        expect { execute }.to change { project.all_pipelines.count }.by(-2 * described_class::STATUSES.count)

        # 1.year.ago is used for non-completed statuses
        expect(read_cache(project).except('other').values.uniq)
          .to all(be_like_time(old_pipelines.last.created_at))
        expect(read_cache(project).slice('other').values)
          .to all(be_like_time(ancient_pipelines.last.created_at))
      end
    end

    context 'when destroyable pipelines are only found in subsequent batches after skipping initial locked pipelines' do
      before do
        stub_const("#{described_class}::BATCH_SIZE", 2)
        # locked the ancient pipelines so that it will be skipped in the first batch
        ::Ci::Pipeline.where(id: ancient_pipelines.map(&:id)).update_all(locked: :artifacts_locked)
      end

      it 'skips locked pipelines and deletes the next available batch, updating cache with their timestamps' do
        # 1 in each 5 completed statuses and
        # 2 in the non-completed statuses as all non-completed statuses are queried together
        expect { execute }.to change {
          project.all_pipelines.count
        }.by(-Ci::Pipeline::COMPLETED_WITH_MANUAL_STATUSES.count - 2)

        expect(read_cache(project).values)
          .to all(be_like_time(old_pipelines.last.created_at).or(be > old_pipelines.last.created_at))
      end
    end

    context 'when all eligible pipelines are filtered out and remaining pipelines are newer than the cutoff' do
      let(:batch_size) { 2 }

      # locked both ancient and old pipelines so that those will be skipped and sets last processed cutoff
      before do
        ::Ci::Pipeline.where(id: (ancient_pipelines + old_pipelines).map(&:id)).update_all(locked: :artifacts_locked)
        stub_const("#{described_class}::BATCH_SIZE", batch_size)
      end

      it 'deletes no pipelines and updates the cache to reflect that processing reached the cutoff time' do
        # because new_pipelines does not match the conditions
        expect { execute }.not_to change { project.all_pipelines.count }

        expect(read_cache(project).values)
          .to all(be_like_time(old_pipelines.last.created_at).or(be > old_pipelines.last.created_at))
      end
    end

    context 'when no pipelines exist within the configured retention time range' do
      before do
        project.update!(ci_delete_pipelines_in_seconds: 365.days.to_i)
        ::Ci::Pipeline.where(id: ancient_pipelines.map(&:id)).update_all(created_at: 365.days + 1.day)
      end

      it 'deletes no pipelines and updates the cache with the configured cutoff timestamp' do
        expect { execute }.not_to change { project.all_pipelines.count }

        expect(read_cache(project).values).to all(be_like_time(365.days.ago).or(be > 365.days.ago))
      end
    end

    context 'when the ci_skip_old_protected_pipelines feature flag is disabled' do
      before do
        ::Ci::Pipeline.where(id: ancient_pipelines.map(&:id)).update_all(protected: true)
        stub_feature_flags(ci_skip_old_protected_pipelines: false)
      end

      it 'includes protected pipelines in the deletion instead of filtering them out' do
        expect { execute }.to change { project.all_pipelines.count }.by(-2 * described_class::STATUSES.flatten.count)
      end
    end

    context 'when the ci_skip_locked_pipelines feature flag is disabled' do
      let!(:ancient_pipelines_id) { ancient_pipelines.map(&:id) }

      before do
        ::Ci::Pipeline.where(id: ancient_pipelines_id).update_all(locked: :artifacts_locked)
        stub_feature_flags(ci_skip_locked_pipelines: false)
      end

      it 'includes locked pipelines in the deletion instead of filtering them out' do
        expect { execute }.to change { project.all_pipelines.count }.by(-2 * described_class::STATUSES.flatten.count)

        expect(::Ci::Pipeline.where(id: ancient_pipelines_id).count).to be(0)
      end
    end

    context 'when both ci_skip_locked_pipelines and ci_skip_old_protected_pipelines feature flags are disabled' do
      before do
        stub_feature_flags(ci_skip_old_protected_pipelines: false)
        stub_feature_flags(ci_skip_locked_pipelines: false)
        ::Ci::Pipeline.where(id: ancient_pipelines.map(&:id)).update_all(protected: true, locked: :artifacts_locked)
      end

      it 'includes both locked and protected pipelines in the deletion' do
        expect { execute }.to change { project.all_pipelines.count }.by(-2 * described_class::STATUSES.flatten.count)
      end
    end

    context 'when multiple consecutive batches contain only skippable pipelines with identical timestamps' do
      let_it_be(:_additional_ancient_pipelines) do
        # first 2 batches will be skipped
        described_class::STATUSES.flatten.each do |status|
          create_list(:ci_pipeline, 5, :protected, :artifacts_locked, project: project, created_at: 1.year.ago - 1.day,
            status: status)
        end
      end

      before do
        ::Ci::Pipeline.where(id: ancient_pipelines.map(&:id)).update_all(protected: true)
        stub_const("#{described_class}::BATCH_SIZE", 2)
      end

      it 'advances past skippable batches without getting stuck in an infinite loop and processes valid pipelines' do
        # deletes old_pipelines
        # 1 in each 5 completed statuses and
        # 2 in the non-completed statuses as all non-completed statuses are queried together
        expect { execute }.to change {
          project.all_pipelines.count
        }.by(-Ci::Pipeline::COMPLETED_WITH_MANUAL_STATUSES.count - 2)
        expect(read_cache(project).values)
          .to all(be_like_time(ancient_pipelines.last.created_at).or(be > ancient_pipelines.last.created_at))

        # calling the service again will not get stuck
        # deletes only 2 pipelines with non-completed statuses
        expect { service.execute }.to change {
          project.all_pipelines.count
        }.by(-2)
        expect(read_cache(project).values)
          .to all(be_like_time(ancient_pipelines.last.created_at).or(be > ancient_pipelines.last.created_at))
      end
    end

    context 'when all pipelines are filtered out due to being protected or locked' do
      before do
        project.all_pipelines.update_all(protected: true)
      end

      it 'deletes no pipelines when none meet the deletion criteria' do
        expect { execute }.not_to change { project.all_pipelines.count }
      end
    end

    context 'when there are pipelines eligible for destruction after filtering' do
      it 'invokes the pipeline destruction service with the correct pipelines and skip_cancel option',
        :aggregate_failures do
        expect_next_instance_of(Ci::DestroyPipelineService) do |instance|
          expect(instance).to receive(:unsafe_execute) do |pipelines, options|
            expect(pipelines).to match_array(ancient_pipelines + old_pipelines)
            expect(options).to eq(skip_cancel: true)
          end.and_call_original
        end

        expect { execute }.to change {
          project.all_pipelines.count
        }.by(-2 * described_class::STATUSES.flatten.count)
        expect(read_cache(project).values)
          .to all(be_like_time(old_pipelines.last.created_at).or(be > old_pipelines.last.created_at))
      end
    end
  end

  context 'when the cache has not been initialized for this project' do
    it 'starts with an empty cache hash' do
      expect(service.instance_variable_get(:@cache_by_status)).to eql({})
    end

    include_examples 'destroy old pipelines'
  end

  context 'when the cache contains previously processed timestamps for all statuses' do
    let(:cache_value) do
      described_class::CACHE_KEYS_BY_STATUSES.to_h do |_k, v|
        [v, 1.year.ago - 2.days]
      end
    end

    before do
      write_cache(project, cache_value)
    end

    include_examples 'destroy old pipelines'

    context 'when all cached timestamps are more recent than the configured retention cutoff time' do
      let(:cache_value) do
        described_class::CACHE_KEYS_BY_STATUSES.to_h do |_k, v|
          [v, 1.week.ago]
        end
      end

      it 'skips all queries and deletions since processing already reached the cutoff, preserving existing cache' do
        expect(Ci::DestroyPipelineService).not_to receive(:new)

        expect { execute }.not_to change { project.all_pipelines.count }

        expect(read_cache(project)).to eq(cache_value.transform_values(&:utc))
        expect(read_cache(project).values.map(&:to_i)).to all(be == 1.week.ago.to_i)
      end
    end

    context 'when cached timestamps for some statuses indicate processing is complete while others need processing' do
      let(:cache_value) do
        described_class::CACHE_KEYS_BY_STATUSES.to_h do |k, v|
          if k == 'success' # only success pipeline is skipped
            [v, 1.week.ago]
          else
            [v, 366.days.ago]
          end
        end
      end

      it 'deletes pipelines only for statuses that have not reached cutoff, updating their cache entries' do
        expect { execute }
          .to change { project.all_pipelines.count }
          .by(-2 * (described_class::STATUSES.flatten.count - 1))
          .and change { read_cache(project).except('success') }
          .and not_change { read_cache(project).slice('success') }
      end
    end
  end

  private

  def read_cache(project)
    Ci::RetentionPolicies::PipelineDeletionCutoffCache.new(project: project).read
  end

  def write_cache(project, values)
    Ci::RetentionPolicies::PipelineDeletionCutoffCache.new(project: project).write(values)
  end
end
