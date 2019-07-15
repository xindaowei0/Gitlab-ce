# frozen_string_literal: true

require 'spec_helper'

describe Projects::CycleAnalytics::EventsController do
  let(:project) { create(:project, :repository) }
  let(:user) { create(:user) }

  before do
    sign_in(user)
    project.add_maintainer(user)
  end

  describe 'cycle analytics not set up flag' do
    context 'with no data' do
      it 'is empty' do
        get(:issue,
            params: {
              namespace_id: project.namespace,
              project_id: project
            },
            format: :json)

        expect(response).to be_success
        expect(JSON.parse(response.body)['events']).to be_empty
      end
    end

    context 'with data' do
      before do
        issue = create(:issue, project: project, created_at: 9.days.ago)
        milestone = create(:milestone, project: project, created_at: 10.days.ago)
        issue.update(milestone: milestone)
      end

      it 'is not empty' do
        get(:issue,
            params: {
              namespace_id: project.namespace,
              project_id: project
            },
            format: :json)

        expect(response).to be_success

        expect(JSON.parse(response.body)['events']).not_to be_empty
      end

      context 'with data older than start date' do
        it 'is empty' do
          get(:issue,
            params: {
              namespace_id: project.namespace,
              project_id: project,
              cycle_analytics:
                {
                  start_date: 7
                }
            },
            format: :json)

          expect(response).to be_success

          expect(JSON.parse(response.body)['events']).to be_empty
        end
      end
    end
  end
end
