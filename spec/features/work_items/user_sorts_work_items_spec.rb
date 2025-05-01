# frozen_string_literal: true

require "spec_helper"

RSpec.describe "User sorts work items", :js, feature_category: :team_planning do
  include Features::SortingHelpers
  include SortingHelper
  include IssueHelpers

  let_it_be(:user) { create(:user) }
  let_it_be(:group) { create(:group) }
  let_it_be(:project) { create(:project_empty_repo, :public, group: group) }
  let_it_be(:issue) { create(:issue, title: 'issue', created_at: Time.zone.now, project: project) }
  let_it_be(:task) { create(:work_item, :task, title: 'task', created_at: Time.zone.now - 60, project: project) }
  let_it_be(:incident) do
    create(:incident, title: 'incident', created_at: Time.zone.now - 120, project: project)
  end

  before_all do
    project.add_owner(user)
  end

  before do
    stub_feature_flags(work_item_planning_view: true)

    sign_in(user)
  end

  it 'sorts by newest' do
    visit project_work_items_path(project)

    expect(first_issue).to include('issue')
    expect(last_issue).to include('incident')
  end
end
