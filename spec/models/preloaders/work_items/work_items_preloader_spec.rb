# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Preloaders::WorkItems::WorkItemsPreloader, feature_category: :team_planning do
  let_it_be(:user) { create(:user) }

  let_it_be(:projects) { create_list(:project, 3, :public, :repository) }
  let_it_be(:project_work_items) { projects.map { |p| create(:work_item, project: p) } }

  it 'does not produce N+1 queries' do
    first_work_item = work_items_with_preloaded_data.first
    clean_work_items = work_items_with_preloaded_data

    expect { access_data(clean_work_items) }.to issue_same_number_of_queries_as { access_data([first_work_item]) }
  end

  private

  def work_items_with_preloaded_data
    i = WorkItem.where(id: project_work_items.map(&:id))
    described_class.new(i, user, [:namespace]).preload_all
    i
  end

  def access_data(work_items)
    work_items.each { |wi| wi.project.namespace }
  end
end
