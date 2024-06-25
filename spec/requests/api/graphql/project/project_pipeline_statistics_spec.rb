# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'rendering project pipeline statistics', feature_category: :fleet_visibility do
  include GraphqlHelpers

  let_it_be(:project) { create(:project) }

  let(:user) { create(:user, maintainer_of: project) }

  let(:fields) do
    <<~QUERY
      weekPipelinesTotals
      weekPipelinesLabels
      monthPipelinesLabels
      monthPipelinesTotals
      yearPipelinesLabels
      yearPipelinesTotals
    QUERY
  end

  let(:query) do
    graphql_query_for(
      'project',
      { 'fullPath' => project.full_path },
      query_graphql_field('pipelineAnalytics', {}, fields)
    )
  end

  it_behaves_like 'a working graphql query' do
    before do
      post_graphql(query, current_user: user)
    end
  end

  it "contains two arrays of 8 elements each for the week pipelines" do
    post_graphql(query, current_user: user)

    expect(graphql_data_at(:project, :pipelineAnalytics, :weekPipelinesTotals).length).to eq(8)
    expect(graphql_data_at(:project, :pipelineAnalytics, :weekPipelinesLabels).length).to eq(8)
  end

  shared_examples 'monthly statistics' do |timestamp, expected_quantity|
    it "contains two arrays of #{expected_quantity} elements each for the month pipelines" do
      travel_to(timestamp) { post_graphql(query, current_user: user) }

      expect(graphql_data_at(:project, :pipelineAnalytics, :monthPipelinesTotals).length).to eq(expected_quantity)
      expect(graphql_data_at(:project, :pipelineAnalytics, :monthPipelinesLabels).length).to eq(expected_quantity)
    end
  end

  it_behaves_like 'monthly statistics', Time.zone.local(2019, 2, 28), 32
  it_behaves_like 'monthly statistics', Time.zone.local(2020, 12, 30), 31
  it_behaves_like 'monthly statistics', Time.zone.local(2020, 12, 31), 32

  it "contains two arrays of 13 elements each for the year pipelines" do
    post_graphql(query, current_user: user)

    expect(graphql_data_at(:project, :pipelineAnalytics, :yearPipelinesTotals).length).to eq(13)
    expect(graphql_data_at(:project, :pipelineAnalytics, :yearPipelinesLabels).length).to eq(13)
  end

  describe 'durationStatistics' do
    let(:fields) do
      <<~QUERY
        durationStatistics {
          p50
          p75
          p90
          p95
          p99
        }
      QUERY
    end

    subject(:perform_request) do
      post_graphql(query, current_user: user)

      graphql_data_at(:project, :pipelineAnalytics, :durationStatistics)
    end

    it_behaves_like 'a working graphql query' do
      before do
        perform_request
      end
    end

    context 'with no completed pipelines' do
      before_all do
        create_pipeline(:running, 35.minutes.ago, 30.minutes)
      end

      let(:expected_duration_statistics) do
        {
          'p50' => nil,
          'p75' => nil,
          'p90' => nil,
          'p95' => nil,
          'p99' => nil
        }
      end

      it { is_expected.to eq(expected_duration_statistics) }
    end

    context 'with completed pipelines' do
      before_all do
        create_pipeline(:success, 35.minutes.ago, 30.minutes)
        create_pipeline(:failed, 2.hours.ago, 1.hour)
        create_pipeline(:canceled, 1.hour.ago, 30.minutes)
        create_pipeline(:skipped, 2.hours.ago, 30.minutes)
        create_pipeline(:manual, 2.hours.ago, 110.minutes)
      end

      let(:expected_duration_statistics) do
        {
          'p50' => 1800.0,
          'p75' => 2250.0,
          'p90' => 3060.0,
          'p95' => 3330.0,
          'p99' => 3546.0
        }
      end

      it { is_expected.to eq(expected_duration_statistics) }

      context 'when number of pipelines is over PIPELINE_LIMIT' do
        let(:expected_duration_statistics) do
          {
            'p50' => 10800.0,
            'p75' => 10800.0,
            'p90' => 10800.0,
            'p95' => 10800.0,
            'p99' => 10800.0
          }
        end

        before do
          stub_const('Resolvers::Ci::ProjectPipelineAnalyticsResolver::PIPELINE_LIMIT', 1)

          create_pipeline(:success, 3.hours.ago, 3.hours)
        end

        it "only takes into account the last PIPELINE_LIMIT pipelines" do
          is_expected.to eq(expected_duration_statistics)
        end
      end
    end

    def create_pipeline(status, started_at, duration)
      pipeline = create(:ci_pipeline, status, project: project, started_at: started_at)

      status = :success if status == :manual
      create(:ci_build, status, pipeline: pipeline, started_at: pipeline.started_at,
        finished_at: pipeline.started_at + duration)

      pipeline.update_duration
      pipeline.save!
    end
  end
end
