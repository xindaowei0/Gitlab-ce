# frozen_string_literal: true

require 'spec_helper'

RSpec.describe ClickHouse::Finders::Ci::FinishedBuildsFinder, :click_house, feature_category: :fleet_visibility do
  include_context 'with CI job analytics test data'

  let(:instance) { described_class.new }

  describe '#for_project' do
    it 'returns builds only for the specified project' do
      result = instance.for_project(project.id).execute

      expect(result.size).to eq(13) # All builds except other_project_builds
      expect(result.pluck('project_id').uniq).to eq([project.id])
    end

    it 'returns empty result for non-existent project' do
      result = instance.for_project(non_existing_record_id).execute

      expect(result).to be_empty
    end
  end

  describe '#select' do
    context 'when selecting allowed columns' do
      it 'returns only the selected columns grouped appropriately' do
        result = instance.for_project(project.id).select(:name).execute

        expect(result.size).to eq(6)
        expect(result.first.keys).to eq(['name'])
        expect(result.pluck('name')).to match_array(%w[compile compile-slow lint rspec ref-build source-build])
      end

      it 'handles multiple columns selection' do
        result = instance.for_project(project.id).select([:name, :stage_id]).execute

        expect(result.first.keys).to match_array(%w[name stage_id])

        # assert grouping
        compile_results = result.select { |r| r['name'] == 'compile' }
        expect(compile_results.size).to eq(1)
        expect(compile_results.first['stage_id']).to eq(stage1.id)
      end
    end

    context 'when selecting disallowed columns' do
      it 'raises ArgumentError' do
        expect do
          instance.select(:invalid_column).execute
        end.to raise_error(ArgumentError, "Cannot select columns: [:invalid_column]. Allowed: name, stage_id")
      end
    end

    context 'with edge cases' do
      it 'loads * when selecting empty array' do
        result = instance.for_project(project.id).select([]).execute

        expect(result.size).to eq(13)
        expect(result.first.keys).to include('name', 'stage_id', 'status', 'project_id')
      end

      it 'loads * when nil is passed' do
        result = instance.for_project(project.id).select(nil).execute

        expect(result.size).to eq(13)
        expect(result.first.keys).to include('name', 'stage_id', 'status', 'project_id')
      end

      it 'handles duplicates properly' do
        result = instance.for_project(project.id).select(:name, :name).execute

        expect(result.size).to eq(6)
        expect(result.first.keys).to eq(['name'])
      end
    end
  end

  describe '#select_aggregations' do
    context 'with valid aggregations' do
      it 'applies multiple aggregations' do
        result = instance.for_project(project.id)
                         .select_aggregations(:mean_duration_in_seconds, :rate_of_success)
                         .execute

        expect(result.first.keys).to include('mean_duration_in_seconds', 'rate_of_success')
      end
    end

    context 'with invalid aggregations' do
      it 'raises ArgumentError' do
        expect do
          instance.select_aggregations(:invalid_aggregation).execute
        end.to raise_error(ArgumentError, /Cannot aggregate columns/)
      end
    end
  end

  describe '#mean_duration_in_seconds' do
    it 'calculates average duration correctly' do
      result = instance.for_project(project.id)
                       .select(:name)
                       .mean_duration_in_seconds
                       .execute

      expect(result).to include(
        a_hash_including('name' => 'compile', 'mean_duration_in_seconds' => 1.0),
        a_hash_including('name' => 'compile-slow', 'mean_duration_in_seconds' => 5.0),
        a_hash_including('name' => 'rspec', 'mean_duration_in_seconds' => be_within(0.01).of(2.67))
      )
    end

    it 'rounds the result to 2 decimal places' do
      result = instance.for_project(project.id)
                       .select(:name)
                       .mean_duration_in_seconds
                       .execute

      expect(result.all? { |r| r['mean_duration_in_seconds'].to_s.split('.').last.size <= 2 }).to be true
    end
  end

  describe '#p95_duration_in_seconds' do
    before do
      # Creating additional builds to ensure the percentile calculation is more accurate
      additional_builds = (1..20).map do |i|
        create(:ci_build, :success,
          project: project,
          pipeline: pipeline,
          ci_stage: stage1,
          name: 'percentile-test',
          started_at: base_time,
          finished_at: base_time + ((i * 100.0) / 1000.0) # adding [100, 200, ..., 2000]
        )
      end
      insert_ci_builds_to_click_house(additional_builds)
    end

    it 'calculates 95th percentile duration correctly' do
      result = instance.for_project(project.id)
                       .select(:name)
                       .p95_duration_in_seconds
                       .execute

      percentile_result = result.find { |r| r['name'] == 'percentile-test' }

      # p95 of 100ms, 200ms, ..., 2000ms should be 1900ms = 1.9 seconds
      expect(percentile_result['p95_duration_in_seconds']).to be_within(0.1).of(1.9)
    end

    it 'rounds the result to 2 decimal places' do
      result = instance.for_project(project.id)
                       .p95_duration_in_seconds
                       .execute

      expect(result.first['p95_duration_in_seconds'].to_s.split('.').last.size <= 2).to be true
    end
  end

  describe '#rate_of_status' do
    context 'with valid status' do
      it 'calculates success rate correctly' do
        result = instance.for_project(project.id)
                         .select(:name)
                         .rate_of_status('success')
                         .execute

        expect(result).to include(
          a_hash_including('name' => 'compile', 'rate_of_success' => 100),
          a_hash_including('name' => 'rspec', 'rate_of_success' => 0)
        )
      end

      it 'calculates failed rate correctly' do
        result = instance.for_project(project.id)
                         .select(:name)
                         .rate_of_failed
                         .execute

        rspec_result = result.find { |r| r['name'] == 'rspec' }

        # rspec: 2 failed out of 3 = 66.67%
        expect(rspec_result['rate_of_failed']).to be_within(0.01).of(66.67)
      end

      it 'rounds off the result to 2 decimal places' do
        result = instance.for_project(project.id)
                         .rate_of_status('failed')
                         .execute

        expect(result.first['rate_of_failed'].to_s.split('.').last.size <= 2).to be true
      end
    end

    context 'with invalid status' do
      it 'raises ArgumentError' do
        expect do
          instance.rate_of_status('invalid_status').execute
        end.to raise_error(ArgumentError,
          "Invalid status: invalid_status. Must be one of: success, failed, canceled, skipped")
      end
    end
  end

  describe 'dynamic status methods' do
    %w[success failed canceled skipped].each do |status|
      describe "#rate_of_#{status}" do
        it "calculates rate correctly" do
          result = instance.for_project(project.id)
                           .select(:stage_id)
                           .public_send(:"rate_of_#{status}")
                           .execute

          expect(result).not_to be_empty
          expect(result.first.keys).to include("rate_of_#{status}")
        end
      end
    end
  end

  describe '#order_by' do
    context 'with aggregated columns' do
      it 'orders by mean duration correctly' do
        result = instance.for_project(project.id)
                         .select(:name)
                         .mean_duration_in_seconds
                         .order_by(:mean_duration_in_seconds)
                         .execute

        durations = result.pluck('mean_duration_in_seconds')
        expect(durations).to eq(durations.sort)
      end

      it 'orders by mean duration DESC correctly' do
        result = instance.for_project(project.id)
                         .select(:name)
                         .mean_duration_in_seconds
                         .order_by(:mean_duration_in_seconds, :desc)
                         .execute

        durations = result.pluck('mean_duration_in_seconds')
        expect(durations).to eq(durations.sort.reverse)
      end
    end

    context 'with non-aggregated columns' do
      it 'orders by name correctly' do
        result = instance.for_project(project.id)
                         .select(:name)
                         .order_by(:name)
                         .execute

        names = result.pluck('name')
        expect(names).to eq(names.sort)
      end
    end

    context 'with invalid parameters' do
      it 'raises ArgumentError for invalid column' do
        expect do
          instance.order_by(:invalid_column).execute
        end.to raise_error(ArgumentError, /Cannot order by column: invalid_column/)
      end

      it 'raises ArgumentError for invalid direction' do
        expect do
          instance.order_by(:name, :invalid_direction).execute
        end.to raise_error(ArgumentError, /Invalid order direction/)
      end
    end
  end

  describe '#group_by' do
    it 'groups by single column correctly' do
      result = instance.for_project(project.id)
                       .select(:stage_id)
                       .execute

      expect(result.size).to eq(4) # stage1, stage2, ref_stage, source_stage
      expect(result.pluck('stage_id')).to match_array([stage1.id, stage2.id, ref_stage.id, source_stage.id])
    end

    it 'groups by multiple columns correctly' do
      result = instance.for_project(project.id)
                       .select(:name, :stage_id)
                       .execute

      expect(result.size).to eq(6) # Each unique name-stage combination
    end

    it 'handles duplicates in grouping' do
      result = instance.for_project(project.id)
                       .select(:name, :name)
                       .execute

      # Should group by name only once
      expect(result.pluck('name')).to match_array(%w[compile compile-slow lint rspec ref-build source-build])
    end

    it 'raises error for invalid columns' do
      expect do
        instance.group_by(:invalid_column).execute
      end.to raise_error(ArgumentError, "Cannot group by column: invalid_column. Allowed: name, stage_id")
    end
  end

  describe 'method chaining' do
    it 'combines multiple operations correctly' do
      result = instance.for_project(project.id)
                       .select([:name, :stage_id])
                       .mean_duration_in_seconds
                       .p95_duration_in_seconds
                       .rate_of_success
                       .rate_of_failed
                       .order_by(:mean_duration_in_seconds, :desc)
                       .limit(3)
                       .execute

      expect(result.size).to be <= 3
      expect(result.first.keys).to include(
        'name', 'stage_id', 'mean_duration_in_seconds',
        'p95_duration_in_seconds', 'rate_of_success', 'rate_of_failed'
      )

      # Assert ordering
      durations = result.pluck('mean_duration_in_seconds')
      expect(durations).to eq(durations.sort.reverse)
    end
  end

  describe 'query examples' do
    it 'finds top 10 slowest builds by p95 duration' do
      result = instance.for_project(project.id)
                       .select(:name)
                       .p95_duration_in_seconds
                       .order_by(:p95_duration_in_seconds, :desc)
                       .limit(10)
                       .execute

      expect(result.size).to be <= 10

      expect(result.first['name']).to eq('compile-slow') # Should be slowest (5 seconds)
    end

    it 'calculates build success rates by stage' do
      result = instance.for_project(project.id)
                       .select(:stage_id)
                       .rate_of_success
                       .rate_of_failed
                       .execute

      stage1_result = result.find { |r| r['stage_id'] == stage1.id }
      stage2_result = result.find { |r| r['stage_id'] == stage2.id }

      # Stage1 has only successful builds
      expect(stage1_result['rate_of_success']).to eq(100.0)
      expect(stage1_result['rate_of_failed']).to eq(0.0)

      # Stage2 has mixed results
      expect(stage2_result['rate_of_success']).to eq(0.0)
      expect(stage2_result['rate_of_failed']).to be > 0
    end
  end

  describe '#execute' do
    it 'returns an array of results' do
      result = instance.for_project(project.id).execute

      expect(result).to be_a(Array)
      expect(result.size).to eq(13)
    end

    it 'returns empty array for queries with no matches' do
      result = instance.for_project(non_existing_record_id).execute

      expect(result).to be_a(Array)
      expect(result).to be_empty
    end
  end

  describe '#to_sql' do
    it 'generates correct SQL for inspection' do
      sql = instance.for_project(123)
                    .select(:name)
                    .mean_duration_in_seconds
                    .to_sql

      expect(sql).to include('SELECT')
      expect(sql).to include('ci_finished_builds')
      expect(sql).to include('project_id')
      expect(sql).to include('mean_duration_in_seconds')
    end
  end

  describe '#to_redacted_sql' do
    it 'redacts sensitive values' do
      sql = instance.for_project(123).to_redacted_sql

      expect(sql).to include('$1')
      expect(sql).not_to include('123')
    end
  end

  describe '#filter_by_job_name' do
    context 'with exact match' do
      it 'returns builds with matching name' do
        result = instance.for_project(project.id)
                         .filter_by_job_name('compile')
                         .execute

        expect(result.size).to eq(5) # 3 successful_fast_builds + 2 successful_slow_builds
        expect(result.pluck('name').uniq).to match_array(%w[compile compile-slow])
      end
    end

    context 'with partial match' do
      it 'returns builds with partially matching name' do
        result = instance.for_project(project.id)
                         .filter_by_job_name('comp')
                         .execute

        expect(result.size).to eq(5) # 3 successful_fast_builds + 2 successful_slow_builds
        expect(result.pluck('name').uniq).to match_array(%w[compile compile-slow])
      end
    end

    context 'with case-insensitive match' do
      it 'returns builds regardless of case' do
        result = instance.for_project(project.id)
                         .filter_by_job_name('COMPILE')
                         .execute

        expect(result.size).to eq(5) # 3 successful_fast_builds + 2 successful_slow_builds
        expect(result.pluck('name').uniq).to match_array(%w[compile compile-slow])
      end
    end

    context 'with no match' do
      it 'returns empty result' do
        result = instance.for_project(project.id)
                         .filter_by_job_name('nonexistent')
                         .execute

        expect(result).to be_empty
      end
    end
  end

  describe '#filter_by_pipeline_attrs', :freeze_time do
    subject(:filter_by_pipeline_attrs) do
      instance.filter_by_pipeline_attrs(**attrs).execute
    end

    context 'with project only' do
      let(:attrs) { { project: project } }

      it 'filters builds by pipeline project' do
        expect(filter_by_pipeline_attrs).not_to be_empty
        expect(filter_by_pipeline_attrs.pluck('pipeline_id')).to include(ref_pipeline.id, source_pipeline.id)
      end
    end

    context 'with time range' do
      let(:from_time) { 1.day.ago }
      let(:to_time) { Time.current }
      let(:attrs) do
        {
          project: project,
          from_time: from_time,
          to_time: to_time
        }
      end

      it 'filters builds by time range' do
        expect(filter_by_pipeline_attrs).not_to be_empty
        expect(filter_by_pipeline_attrs.pluck('pipeline_id')).to include(ref_pipeline.id, source_pipeline.id)
      end
    end

    context 'with source' do
      let(:attrs) do
        {
          project: project,
          source: 'web'
        }
      end

      it 'filters builds by pipeline source' do
        expect(filter_by_pipeline_attrs).not_to be_empty
        expect(filter_by_pipeline_attrs.pluck('pipeline_id')).to include(source_pipeline.id)
      end
    end

    context 'with ref' do
      let(:attrs) do
        {
          project: project,
          ref: 'feature-branch'
        }
      end

      it 'filters builds by pipeline ref' do
        expect(filter_by_pipeline_attrs).not_to be_empty
        expect(filter_by_pipeline_attrs.pluck('pipeline_id')).to include(ref_pipeline.id)
      end
    end

    context 'with multiple filters' do
      let(:attrs) do
        {
          project: project,
          from_time: 1.day.ago,
          to_time: Time.current,
          source: 'push',
          ref: 'feature-branch'
        }
      end

      it 'combines all filters correctly' do
        expect(filter_by_pipeline_attrs).not_to be_empty
        expect(filter_by_pipeline_attrs.pluck('pipeline_id')).to include(ref_pipeline.id)
      end
    end
  end

  describe 'edge cases and error handling' do
    it 'handles empty results gracefully' do
      result = instance.for_project(project.id)
                       .select(:name)
                       .where(name: 'non-existent-build')
                       .execute

      expect(result).to be_empty
    end

    it 'handles filtering correctly' do
      result = instance.for_project(project.id)
                       .where(status: 'success')
                       .select(:name)
                       .execute

      expect(result.pluck('name')).to match_array(%w[compile compile-slow ref-build source-build])
    end
  end
end
