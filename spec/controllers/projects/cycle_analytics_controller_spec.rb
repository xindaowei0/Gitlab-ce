# frozen_string_literal: true

require 'spec_helper'

describe Projects::CycleAnalyticsController do
  let(:project) { create(:project, :repository) }
  let(:user) { create(:user) }

  before do
    sign_in(user)
    project.add_maintainer(user)
  end

  context "when 'new_api' param is given it uses the new backend" do
    describe "GET 'show'" do
      it 'provides the list of available stages' do
        get(:show,
            format: :json,
            params: {
              new_api: true,
              namespace_id: project.namespace,
              project_id: project
            })

        expect(response).to be_success

        stage_names = json_response["stages"].map { |r| r["name"] }
        expect(stage_names.size).to eq(Gitlab::Analytics::CycleAnalytics::DefaultStages.all.size)
        expect(stage_names.first).to eq('Issue')
      end
    end

    describe "GET 'median'" do
      it 'provides the median value for a given stage' do
        stage_name = Gitlab::Analytics::CycleAnalytics::DefaultStages.params_for_issue_stage[:name]

        median_double = instance_double(Gitlab::Analytics::CycleAnalytics::Median, seconds: 10)
        allow_any_instance_of(Gitlab::Analytics::CycleAnalytics::DataCollector).to receive(:median).and_return(median_double)

        get(:median,
            format: :json,
            params: {
              new_api: true,
              stage_id: stage_name,
              start_date: '2018-01-01',
              namespace_id: project.namespace,
              project_id: project
            })

        expect(response).to be_success
        expect(json_response["value"]).to eq(median_double.seconds)
      end
    end
  end

  context "counting page views for 'show'" do
    it 'increases the counter' do
      expect(Gitlab::UsageDataCounters::CycleAnalyticsCounter).to receive(:count).with(:views)

      get(:show,
          params: {
            namespace_id: project.namespace,
            project_id: project
          })

      expect(response).to be_success
    end
  end

  describe 'cycle analytics not set up flag' do
    context 'with no data' do
      it 'is true' do
        get(:show,
            params: {
              namespace_id: project.namespace,
              project_id: project
            })

        expect(response).to be_success
        expect(assigns(:cycle_analytics_no_data)).to eq(true)
      end
    end

    context 'with data' do
      before do
        issue = create(:issue, project: project, created_at: 4.days.ago)
        milestone = create(:milestone, project: project, created_at: 5.days.ago)
        issue.update(milestone: milestone)

        create_merge_request_closing_issue(user, project, issue)
      end

      it 'is false' do
        get(:show,
            params: {
              namespace_id: project.namespace,
              project_id: project
            })

        expect(response).to be_success
        expect(assigns(:cycle_analytics_no_data)).to eq(false)
      end
    end
  end
end
