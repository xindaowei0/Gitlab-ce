# frozen_string_literal: true

require 'spec_helper'

module TransferAssociations
  class Constants
    BASE_ASSOCIATIONS = [
      :author, :updated_by, :project, :duplicated_to, :last_edited_by, :closed_by, :work_item_type,
      :correct_work_item_type, :moved_to, :moved_from, :promoted_to_epic,
      :synced_epic, :sync_object, :namespace
    ].freeze

    WIDGETS_ASSOCIATIONS = {
      assignees: [:assignees, :issue_assignees, :assignees_by_name_and_id],
      award_emoji: [:award_emoji, :own_award_emoji],
      crm_contacts: [:customer_relations_contacts, :issue_customer_relations_contacts],
      current_user_todos: [:todos],
      description: [:own_description_versions, :description_versions],
      designs: [:designs, :design_versions], # DesignManagement::Action ???
      development: [:merge_requests_closing_issues],
      email_participants: [:issue_email_participants, :email],
      hierarchy: [
        :work_item_parent, :work_item_children, :work_item_children_by_relative_position,
        :epic, :epic_issue, :parent_link, :child_links
      ],
      labels: [
        :own_label_links, :own_labels, :label_links, :labels, :own_resource_label_events, :resource_label_events
      ],
      linked_items: [], # linked_work_items
      milestone: [:milestone, :resource_milestone_events],
      notes: [:own_notes, :notes, :note_authors, :user_note_authors],
      notifications: [:sent_notifications, :subscriptions, :own_subscriptions],
      participants: [:user_mentions],
      start_and_due_date: [:dates_source],
      time_tracking: [:timelogs],
      color: [:color],
      health_status: [],
      iteration: [:iteration, :resource_iteration_events],
      progress: [:progress],
      requirement_legacy: [:requirement],
      rolledup_dates: [],
      status: [],
      test_reports: [:test_reports],
      weight: [:weights_source, :resource_weight_events]
    }.freeze
  end
end

RSpec.describe 'validate transferable associations', feature_category: :team_planning do
  it 'handles transfer for all work item associations' do
    transfer_associations = [
      TransferAssociations::Constants::BASE_ASSOCIATIONS,
      TransferAssociations::Constants::WIDGETS_ASSOCIATIONS.values,
      ::WorkItem.non_widgets_associations.values
    ].flatten

    expect(::WorkItem.reflect_on_all_associations.map(&:name)).to match_array(transfer_associations)
  end
end
