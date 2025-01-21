# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'ClickHouse temp test', :click_house, feature_category: :database do
  include ClickHouseHelpers
  let_it_be(:group) { create(:group) }
  let_it_be(:subgroup) { create(:group, parent: group) }
  let_it_be_with_refind(:project) { create(:project, group: subgroup) }
  let_it_be_with_refind(:project2) { create(:project, group: group) }
  let_it_be(:current_user) { create(:user) }

  let(:from) { 14.days.ago }
  let(:to) { 1.day.ago }

  let(:pipelines) do
    [
      create_pipeline(project, :failed, from + 1.day, 30.minutes),
      create_pipeline(project, :failed, from + 1.day, 30.minutes),
      create_pipeline(project, :failed, from + 1.day, 30.minutes),
      create_pipeline(project, :failed, from + 2.days, 30.minutes),
      create_pipeline(project, :failed, from + 2.days, 15.days), # outside of time frame
      create_pipeline(project, :success, from + 3.days, 30.minutes),
      create_pipeline(project2,:failed, from + 4.days, 30.minutes),
      create_pipeline(project2,:failed, from + 4.days, 30.minutes),
      create_pipeline(project2,:failed, from + 4.days, 30.minutes),
      create_pipeline(project2,:failed, from + 4.days, 30.minutes),
      create_pipeline(project2,:failed, from + 4.days, 30.minutes)
    ]
  end

  before do
    insert_ci_pipelines_to_click_house(pipelines)
    binding.irb
  end

  it 'tests' do
    expect(1).to eq(1)
  end

  def create_pipeline(project, status, started_at, duration)
    build_stubbed(:ci_pipeline, status,
      project: project,
      created_at: 1.second.before(started_at), started_at: started_at, finished_at: duration.after(started_at),
      duration: duration)
  end
end
