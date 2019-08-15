# frozen_string_literal: true

require 'spec_helper'

describe Projects::CycleAnalytics::RecordsController do
  let(:project) { create(:project) }
  let(:user) { create(:user) }

  before do
    sign_in(user)
  end

  describe "GET 'index'" do
    it 'succeeds' do
      project.add_maintainer(user)

      stage_name = Gitlab::Analytics::CycleAnalytics::DefaultStages.params_for_issue_stage[:name]

      records_fetcher_double = instance_double(Gitlab::Analytics::CycleAnalytics::RecordsFetcher, serialized_records: [{ a: 1 }])
      allow_any_instance_of(Gitlab::Analytics::CycleAnalytics::DataCollector).to receive(:records_fetcher).and_return(records_fetcher_double)

      get(:index,
          format: :json,
          params: {
            stage_id: stage_name,
            start_date: '2018-01-01',
            namespace_id: project.namespace,
            project_id: project
          })

      expect(response).to be_success
      expect(json_response).to eq([{ 'a' => 1 }])
    end

    it 'renders 404' do
      project.add_guest(user)

      get(:index,
          format: :json,
          params: {
            stage_id: 'does_not_matter',
            start_date: '2018-01-01',
            namespace_id: project.namespace,
            project_id: project
          })

      expect(response).to be_not_found
    end
  end
end
