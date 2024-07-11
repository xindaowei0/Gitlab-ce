# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Users::ReassignPlaceholderUserRecordsService, feature_category: :importers do
  let_it_be(:namespace) { create(:namespace) }
  let_it_be_with_reload(:source_user) do
    create(:import_source_user,
      :with_placeholder_user,
      :with_reassign_to_user,
      :reassignment_in_progress,
      namespace: namespace
    )
  end

  let_it_be_with_reload(:other_source_user) do
    create(:import_source_user,
      :with_placeholder_user,
      :with_reassign_to_user,
      :reassignment_in_progress,
      namespace: namespace
    )
  end

  let_it_be(:placeholder_user_id) { source_user.placeholder_user_id }
  let_it_be(:other_placeholder_user_id) { other_source_user.placeholder_user_id }
  let_it_be(:real_user_id) { source_user.reassign_to_user_id }

  # MergeRequests
  let_it_be_with_reload(:merge_requests) { create_list(:merge_request, 3, author_id: placeholder_user_id) }
  let_it_be_with_reload(:other_merge_request) do
    create(:merge_request, author_id: other_placeholder_user_id)
  end

  let_it_be(:merge_request_references) do
    merge_requests.each do |merge_request|
      create_placeholder_reference(source_user, merge_request, user_column: 'author_id')
    end
  end

  let_it_be(:other_merge_request_reference) do
    create_placeholder_reference(other_source_user, other_source_user, user_column: 'author_id')
  end

  # MergeRequestApprovals
  let_it_be_with_reload(:merge_request_approval) do
    create(:approval, merge_request: other_merge_request, user_id: placeholder_user_id)
  end

  let_it_be_with_reload(:other_merge_request_approval) do
    create(:approval, merge_request: merge_requests[0], user_id: other_placeholder_user_id)
  end

  let_it_be(:merge_request_approval_reference) do
    create_placeholder_reference(source_user, merge_request_approval, user_column: 'user_id')
  end

  let_it_be(:other_merge_request_approval_reference) do
    create_placeholder_reference(other_source_user, other_merge_request_approval, user_column: 'user_id')
  end

  # Issue
  let_it_be_with_reload(:issue) { create(:issue, author_id: placeholder_user_id) }
  let_it_be(:issue_reference) do
    create_placeholder_reference(source_user, issue, user_column: 'author_id')
  end

  # IssueAssignee
  let_it_be_with_reload(:issue_assignee) do
    issue.issue_assignees.create!(user_id: placeholder_user_id, issue_id: issue.id)
  end

  let_it_be(:issue_assignee_reference) do
    create_placeholder_reference(
      source_user,
      issue_assignee,
      user_column: 'user_id',
      composite_key: { user_id: placeholder_user_id, issue_id: issue.id })
  end

  # Notes
  let_it_be_with_reload(:authored_note) { create(:note, author_id: placeholder_user_id) }
  let_it_be_with_reload(:updated_note) { create(:note, updated_by_id: placeholder_user_id) }
  let_it_be(:authored_note_reference) do
    create_placeholder_reference(source_user, authored_note, user_column: 'author_id')
  end

  let_it_be(:updated_note_reference) do
    create_placeholder_reference(source_user, updated_note, user_column: 'updated_by_id')
  end

  # GroupMembers
  let_it_be_with_reload(:group_member) { create(:group_member, user_id: placeholder_user_id) }
  let_it_be(:group_member_reference) { create_placeholder_reference(source_user, group_member, user_column: 'user_id') }

  subject(:service) { described_class.new(source_user) }

  describe '#execute', :aggregate_failures do
    it 'updates actual records from the source user\'s placeholder reference records' do
      expect { service.execute }.to change { merge_requests[0].reload.author_id }
        .from(placeholder_user_id).to(real_user_id)
        .and change { merge_requests[1].reload.author_id }.from(placeholder_user_id).to(real_user_id)
        .and change { merge_requests[2].reload.author_id }.from(placeholder_user_id).to(real_user_id)
        .and change { merge_request_approval.reload.user_id }.from(placeholder_user_id).to(real_user_id)
        .and change { issue.reload.author_id }.from(placeholder_user_id).to(real_user_id)
        .and change { authored_note.reload.author_id }.from(placeholder_user_id).to(real_user_id)
        .and change { updated_note.reload.updated_by_id }.from(placeholder_user_id).to(real_user_id)
        .and change { group_member.reload.user_id }.from(placeholder_user_id).to(real_user_id)
        .and change { IssueAssignee.where({ user_id: real_user_id, issue_id: issue.id }).count }.from(0).to(1)
    end

    it 'completes the reassignment' do
      service.execute

      expect(source_user.reload.completed?).to eq(true)
    end

    it 'does not update any records that do not belong to the source user' do
      expect { service.execute }.to not_change { other_merge_request.reload.author_id }.from(other_placeholder_user_id)
        .and not_change { other_merge_request_approval.reload.user_id }.from(other_placeholder_user_id)
    end

    it 'deletes placeholder references for the source user' do
      expect { service.execute }.to change {
        Import::SourceUserPlaceholderReference.where(source_user: source_user).count
      }.to(0)
    end

    context 'when the source user is not in reassignment_in_progress status' do
      before do
        source_user.update!(status: 0)
      end

      it 'does not reassign any contributions' do
        expect { service.execute }.to not_change { merge_requests[0].reload.author_id }.from(placeholder_user_id)
          .and not_change { merge_requests[1].reload.author_id }.from(placeholder_user_id)
          .and not_change { merge_requests[2].reload.author_id }.from(placeholder_user_id)
          .and not_change { merge_request_approval.reload.user_id }.from(placeholder_user_id)
          .and not_change { issue.reload.author_id }.from(placeholder_user_id)
          .and not_change { authored_note.reload.author_id }.from(placeholder_user_id)
          .and not_change { updated_note.reload.updated_by_id }.from(placeholder_user_id)
          .and not_change { group_member.reload.user_id }.from(placeholder_user_id)
          .and not_change { IssueAssignee.where({ user_id: real_user_id, issue_id: issue.id }).count }.from(0)
      end

      it 'does not complete the source user' do
        expect { service.execute }.to not_change { source_user.status }
      end

      it 'does not delete and placeholder references' do
        expect { service.execute }.to not_change {
          Import::SourceUserPlaceholderReference.where(source_user: source_user).count
        }
      end
    end
  end

  def create_placeholder_reference(source_user, object, user_column:, composite_key: nil)
    numeric_key = object.id if composite_key.nil?

    create(
      :import_source_user_placeholder_reference,
      source_user: source_user,
      namespace: source_user.namespace,
      model: object.class.name,
      user_reference_column: user_column,
      numeric_key: numeric_key,
      composite_key: composite_key
    )
  end
end
