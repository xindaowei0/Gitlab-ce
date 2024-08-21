# frozen_string_literal: true

require 'spec_helper'

# rubocop:disable RSpec/MultipleMemoizedHelpers -- TODO create an issue to address this as a follow-up
RSpec.describe Import::ReassignPlaceholderUserRecordsService, feature_category: :importers do
  let_it_be(:current_user) { create(:user) }
  let_it_be(:namespace) { create(:group) }
  let_it_be_with_reload(:source_user) do
    create(:import_source_user,
      :with_reassign_to_user,
      :reassignment_in_progress,
      namespace: namespace
    )
  end

  let_it_be_with_reload(:other_source_user) do
    create(:import_source_user,
      :with_reassign_to_user,
      :reassignment_in_progress,
      namespace: namespace
    )
  end

  let_it_be(:placeholder_user_id) { source_user.placeholder_user_id }
  let_it_be(:other_placeholder_user_id) { other_source_user.placeholder_user_id }
  let_it_be(:real_user) { source_user.reassign_to_user }
  let_it_be(:real_user_id) { real_user.id }

  # MergeRequests
  let_it_be_with_reload(:merge_requests) { create_list(:merge_request, 3, author_id: placeholder_user_id) }

  let_it_be_with_reload(:other_merge_request) do
    create(:merge_request, author_id: other_placeholder_user_id)
  end

  # Approvals
  let_it_be_with_reload(:merge_request_approval) do
    create(:approval, merge_request: other_merge_request, user_id: placeholder_user_id)
  end

  let_it_be_with_reload(:merge_request_approval_2) do
    create(:approval, merge_request: merge_requests[0], user_id: placeholder_user_id)
  end

  let_it_be_with_reload(:other_merge_request_approval) do
    create(:approval, merge_request: merge_requests[0], user_id: other_placeholder_user_id)
  end

  # Issues
  let_it_be_with_reload(:issue) { create(:issue, author_id: placeholder_user_id, closed_by_id: placeholder_user_id) }
  let_it_be_with_reload(:issue_closed) { create(:issue, closed_by_id: placeholder_user_id) }

  # IssueAssignees
  let_it_be_with_reload(:issue_assignee) do
    issue.issue_assignees.create!(user_id: placeholder_user_id, issue_id: issue.id)
  end

  # Notes
  let_it_be_with_reload(:authored_note) { create(:note, author_id: placeholder_user_id) }
  let_it_be_with_reload(:updated_note) { create(:note, updated_by_id: placeholder_user_id) }

  # Groups and projects for membership
  let_it_be_with_refind(:group) { create(:group, parent: namespace) }
  let_it_be_with_refind(:subgroup1) { create(:group, parent: group) }
  let_it_be_with_refind(:subgroup2) { create(:group, parent: group) }
  let_it_be_with_refind(:subgroup1_project1) { create(:project, group: subgroup1) }
  let_it_be_with_refind(:subgroup1_project2) { create(:project, group: subgroup1) }

  # Ci::Builds - schema is gitlab_ci
  # Temporarily disabling ci_build tests - https://gitlab.com/gitlab-org/gitlab/-/issues/478097
  # let_it_be_with_reload(:ci_build) { create(:ci_build, user_id: placeholder_user_id) }

  let_it_be(:today) { Date.today }

  subject(:service) { described_class.new(source_user, current_user: current_user) }

  before_all do
    # Create import_source_user_placeholder_reference for memoized records
    # MergeRequests
    merge_requests.each { |mr| create_placeholder_reference(source_user, mr, user_column: 'author_id') }
    create_placeholder_reference(other_source_user, other_merge_request, user_column: 'author_id')

    # Approvals
    create_placeholder_reference(source_user, merge_request_approval, user_column: 'user_id')
    create_placeholder_reference(source_user, merge_request_approval_2, user_column: 'user_id')
    create_placeholder_reference(other_source_user, other_merge_request_approval, user_column: 'user_id')

    # Issues
    create_placeholder_reference(source_user, issue, user_column: 'author_id')
    create_placeholder_reference(source_user, issue, user_column: 'closed_by_id')
    create_placeholder_reference(source_user, issue_closed, user_column: 'closed_by_id')

    # IssueAssignees
    create_placeholder_reference(
      source_user,
      issue.issue_assignees.find_by(user_id: placeholder_user_id),
      user_column: 'user_id',
      composite_key: { user_id: placeholder_user_id, issue_id: issue.id }
    )

    # Notes
    create_placeholder_reference(source_user, authored_note, user_column: 'author_id')
    create_placeholder_reference(source_user, updated_note, user_column: 'updated_by_id')

    # Member placeholder references
    create(:import_placeholder_membership, :for_group,
      source_user: source_user,
      group: group,
      access_level: Gitlab::Access::GUEST)
    create(:import_placeholder_membership, :for_group,
      source_user: source_user,
      group: subgroup1,
      access_level: Gitlab::Access::REPORTER,
      expires_at: today + 1.day
    )
    create(:import_placeholder_membership,
      source_user: source_user,
      project: subgroup1_project1,
      access_level: Gitlab::Access::DEVELOPER
    )
    create(:import_placeholder_membership,
      source_user: source_user,
      project: subgroup1_project2,
      access_level: Gitlab::Access::MAINTAINER,
      expires_at: today + 2.days
    )

    create(:import_placeholder_membership, :for_group, source_user: other_source_user, group: subgroup2)
    create(:import_placeholder_membership, source_user: other_source_user, project: subgroup1_project1)

    # Ci::Builds
    # Temporarily disabling ci_build tests - https://gitlab.com/gitlab-org/gitlab/-/issues/478097
    # create_placeholder_reference(source_user, ci_build, user_column: 'user_id')
  end

  describe '#execute', :aggregate_failures do
    shared_examples 'a successful reassignment' do
      it 'completes the reassignment' do
        service.execute

        expect(source_user.reload).to be_completed
      end

      it 'does not update any records that do not belong to the source user' do
        expect { service.execute }.to not_change { other_merge_request.reload.author_id }
          .from(other_placeholder_user_id)
          .and not_change { other_merge_request_approval.reload.user_id }.from(other_placeholder_user_id)
          .and not_change { other_source_user.reassign_to_user.groups.count }.from(0)
          .and not_change { other_source_user.reassign_to_user.projects.count }.from(0)
      end

      it 'does not delete any placeholder references that do not belong to the source user' do
        expect { service.execute }
          .to not_change { Import::SourceUserPlaceholderReference.where(source_user: other_source_user).count }
          .and not_change { Import::Placeholders::Membership.where(source_user: other_source_user).count }
      end
    end

    context 'when a user can be reassigned without error' do
      it 'updates actual records from the source user\'s placeholder reference records' do
        expect { service.execute }.to change { merge_requests[0].reload.author_id }
          .from(placeholder_user_id).to(real_user_id)
          .and change { merge_requests[1].reload.author_id }.from(placeholder_user_id).to(real_user_id)
          .and change { merge_requests[2].reload.author_id }.from(placeholder_user_id).to(real_user_id)
          .and change { merge_request_approval.reload.user_id }.from(placeholder_user_id).to(real_user_id)
          .and change { merge_request_approval_2.reload.user_id }.from(placeholder_user_id).to(real_user_id)
          .and change { issue.reload.author_id }.from(placeholder_user_id).to(real_user_id)
          .and change { issue.reload.closed_by_id }.from(placeholder_user_id).to(real_user_id)
          .and change { issue_closed.reload.closed_by_id }.from(placeholder_user_id).to(real_user_id)
          .and change { authored_note.reload.author_id }.from(placeholder_user_id).to(real_user_id)
          .and change { updated_note.reload.updated_by_id }.from(placeholder_user_id).to(real_user_id)
          .and change { IssueAssignee.where({ user_id: real_user_id, issue_id: issue.id }).count }.from(0).to(1)
      end

      it 'creates memberships for the real user' do
        service.execute

        expect(group.members).to contain_exactly(
          have_attributes(
            user: real_user,
            access_level: Gitlab::Access::GUEST,
            created_by_id: current_user.id,
            expires_at: nil
          )
        )
        expect(subgroup1.members).to contain_exactly(
          have_attributes(
            user: real_user,
            access_level: Gitlab::Access::REPORTER,
            created_by_id: current_user.id,
            expires_at: today + 1.day
          )
        )
        expect(subgroup1_project1.reload.members).to contain_exactly(
          have_attributes(
            user: real_user,
            access_level: Gitlab::Access::DEVELOPER,
            created_by_id: current_user.id,
            expires_at: nil
          )
        )
        expect(subgroup1_project2.reload.members).to contain_exactly(
          have_attributes(
            user: real_user,
            access_level: Gitlab::Access::MAINTAINER,
            created_by_id: current_user.id,
            expires_at: today + 2.days
          )
        )

        expect(subgroup2.members).to be_empty
      end

      it 'deletes reassigned placeholder references for the source user' do
        expect { service.execute }
          .to change { Import::SourceUserPlaceholderReference.where(source_user: source_user).count }.to(0)
          .and change { Import::Placeholders::Membership.where(source_user: source_user).count }.to(0)
      end

      it_behaves_like 'a successful reassignment'

      context 'when a project has been transferred out of the root namespace' do
        before_all do
          subgroup1_project1.reload.update!(group: create(:group))
        end

        it 'does not create memberships for that project' do
          service.execute

          expect(subgroup1_project1.reload.members).to be_empty
        end

        it 'still deletes all member references for the source user' do
          expect { service.execute }
            .to change { Import::Placeholders::Membership.where(source_user: source_user).count }.to(0)
        end
      end

      context 'when a group has been transferred out of the root namespace' do
        before_all do
          subgroup1.reload.update!(parent: create(:group))
        end

        it 'does not create memberships for that group or ancestors' do
          service.execute

          expect(subgroup1.members).to be_empty
        end

        it 'still deletes all member references for the source user' do
          expect { service.execute }
            .to change { Import::Placeholders::Membership.where(source_user: source_user).count }.to(0)
        end
      end

      context 'when user has existing lower level direct project membership' do
        before_all do
          subgroup1_project1.add_guest(real_user)
        end

        it 'upgrades the level of membership' do
          service.execute

          expect(subgroup1_project1.reload.members).to contain_exactly(
            have_attributes(
              user: real_user,
              access_level: Gitlab::Access::DEVELOPER
            )
          )
        end
      end

      context 'when user has existing higher level direct project membership' do
        before_all do
          subgroup1_project1.add_maintainer(real_user)
        end

        it 'preserves the existing level of membership' do
          service.execute

          expect(subgroup1_project1.reload.members).to contain_exactly(
            have_attributes(
              user: real_user,
              access_level: Gitlab::Access::MAINTAINER
            )
          )
        end
      end

      context 'when user has existing lower level inherited project membership' do
        before_all do
          subgroup1.add_reporter(real_user)
        end

        it 'creates a direct project membership and preserves the inherited membership' do
          service.execute

          expect(subgroup1.members).to contain_exactly(
            have_attributes(
              user: real_user,
              access_level: Gitlab::Access::REPORTER
            )
          )
          expect(subgroup1_project1.reload.members).to contain_exactly(
            have_attributes(
              user: real_user,
              access_level: Gitlab::Access::DEVELOPER
            )
          )
        end
      end

      context 'when user has existing higher level inherited project membership' do
        before_all do
          subgroup1.add_maintainer(real_user)
        end

        it 'does not create a direct project membership and preserves the inherited membership' do
          service.execute

          expect(subgroup1.members).to contain_exactly(
            have_attributes(
              user: real_user,
              access_level: Gitlab::Access::MAINTAINER
            )
          )
          expect(subgroup1_project1.reload.members).to be_empty
        end
      end

      context 'when user has existing lower level direct group membership' do
        before_all do
          subgroup1.add_guest(real_user)
        end

        it 'upgrades the level of membership' do
          service.execute

          expect(subgroup1.members).to contain_exactly(
            have_attributes(
              user: real_user,
              access_level: Gitlab::Access::REPORTER
            )
          )
        end
      end

      context 'when user has existing higher level direct group membership' do
        before_all do
          subgroup1.add_owner(real_user)
        end

        it 'preserves the existing level of membership' do
          service.execute

          expect(subgroup1.members).to contain_exactly(
            have_attributes(
              user: real_user,
              access_level: Gitlab::Access::OWNER
            )
          )
        end
      end

      context 'when user has existing lower level inherited group membership' do
        before_all do
          group.add_guest(real_user)
        end

        it 'creates a direct group membership and preserves the inherited membership' do
          service.execute

          expect(group.members).to contain_exactly(
            have_attributes(
              user: real_user,
              access_level: Gitlab::Access::GUEST
            )
          )
          expect(subgroup1.members).to contain_exactly(
            have_attributes(
              user: real_user,
              access_level: Gitlab::Access::REPORTER
            )
          )
        end
      end

      context 'when user has existing higher level inherited group membership' do
        before_all do
          group.add_owner(real_user)
        end

        it 'does not create a direct group membership and preserves the inherited membership' do
          service.execute

          expect(group.members).to contain_exactly(
            have_attributes(
              user: real_user,
              access_level: Gitlab::Access::OWNER
            )
          )
          expect(subgroup1.members).to be_empty
        end
      end
    end

    context 'when the source user is not in reassignment_in_progress status' do
      before do
        source_user.update!(status: 0)
      end

      it 'does not reassign any contributions or create memberships' do
        expect { service.execute }.to not_change { merge_requests[0].reload.author_id }.from(placeholder_user_id)
          .and not_change { merge_requests[1].reload.author_id }.from(placeholder_user_id)
          .and not_change { merge_requests[2].reload.author_id }.from(placeholder_user_id)
          .and not_change { merge_request_approval.reload.user_id }.from(placeholder_user_id)
          .and not_change { merge_request_approval_2.reload.user_id }.from(placeholder_user_id)
          .and not_change { issue.reload.author_id }.from(placeholder_user_id)
          .and not_change { authored_note.reload.author_id }.from(placeholder_user_id)
          .and not_change { updated_note.reload.updated_by_id }.from(placeholder_user_id)
          .and not_change { IssueAssignee.where({ user_id: real_user_id, issue_id: issue.id }).count }.from(0)
          .and not_change { Member.count }
      end

      it 'does not complete the source user' do
        expect { service.execute }.to not_change { source_user.status }
      end

      it 'does not delete any placeholder references' do
        expect { service.execute }
          .to not_change { Import::SourceUserPlaceholderReference.count }
          .and not_change { Import::Placeholders::Membership.count }
      end
    end

    context 'when a placeholder reference is for a nonexistant model' do
      let_it_be(:invalid_model) { 'ThisWillNeverMapToARealModel' }
      let_it_be(:user_reference_column) { 'user_id' }

      let_it_be(:invalid_placeholder_reference) do
        create(
          :import_source_user_placeholder_reference,
          source_user: source_user,
          model: invalid_model,
          user_reference_column: user_reference_column
        )
      end

      it 'logs an error' do
        expect(::Import::Framework::Logger).to receive(:error).with(
          hash_including(
            message: "#{invalid_model} is not a model, #{user_reference_column} cannot be reassigned.",
            source_user_id: source_user.id
          )
        )

        service.execute
      end

      it 'does not delete the invalid placeholder reference' do
        expect { service.execute }.not_to change { invalid_placeholder_reference.reload.present? }.from(true)
      end

      it 'completes the reassignment' do
        service.execute

        expect(source_user.reload).to be_completed
      end
    end

    context 'when a record is no longer unique before reassignment' do
      let_it_be_with_reload(:duplicate_merge_request_approval) do
        create(:approval, merge_request: other_merge_request, user_id: real_user_id)
      end

      it 'updates actual records except non-unique record', :aggregate_failures do
        expect { service.execute }.to change { merge_requests[0].reload.author_id }
          .from(placeholder_user_id).to(real_user_id)
          .and change { merge_requests[1].reload.author_id }.from(placeholder_user_id).to(real_user_id)
          .and change { merge_requests[2].reload.author_id }.from(placeholder_user_id).to(real_user_id)
          .and change { merge_request_approval_2.reload.user_id }.from(placeholder_user_id).to(real_user_id)
          .and change { issue.reload.author_id }.from(placeholder_user_id).to(real_user_id)
          .and change { issue.reload.closed_by_id }.from(placeholder_user_id).to(real_user_id)
          .and change { issue_closed.reload.closed_by_id }.from(placeholder_user_id).to(real_user_id)
          .and change { authored_note.reload.author_id }.from(placeholder_user_id).to(real_user_id)
          .and change { updated_note.reload.updated_by_id }.from(placeholder_user_id).to(real_user_id)
          .and change { IssueAssignee.where({ user_id: real_user_id, issue_id: issue.id }).count }.from(0).to(1)

        expect { service.execute }.not_to change { merge_request_approval.reload.user_id }.from(placeholder_user_id)
      end

      it 'logs a warning' do
        expect(::Import::Framework::Logger).to receive(:warn).with({
          message: "Unable to reassign record, reassigned user is invalid or not unique",
          source_user_id: source_user.id
        })

        service.execute
      end

      it 'does not delete placeholder references for unassigned records' do
        expect { service.execute }.to change {
          Import::SourceUserPlaceholderReference.where(source_user: source_user).count
        }.to(1)

        expect(
          Import::SourceUserPlaceholderReference.where(source_user: source_user).pluck(:numeric_key)
        ).to eq([merge_request_approval.id])
      end

      it_behaves_like 'a successful reassignment'
    end
  end

  def create_placeholder_reference(source_user, object, user_column:, composite_key: nil)
    numeric_key = object.id if composite_key.nil?

    create(
      :import_source_user_placeholder_reference,
      source_user: source_user,
      model: object.class.name,
      user_reference_column: user_column,
      numeric_key: numeric_key,
      composite_key: composite_key
    )
  end
end
# rubocop:enable RSpec/MultipleMemoizedHelpers
