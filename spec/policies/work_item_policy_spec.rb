# frozen_string_literal: true

require 'spec_helper'

# rubocop:disable Layout/LineLength -- defined a work item for every case
RSpec.describe WorkItemPolicy, :aggregate_failures, feature_category: :team_planning do
  let_it_be(:private_group) { create(:group, :private) }
  let_it_be(:public_group) { create(:group, :public) }
  let_it_be(:private_project) { create(:project, :private, group: private_group) }
  let_it_be(:public_project) { create(:project, :public, group: public_group) }

  let_it_be(:admin) { create(:user, :admin) }
  let_it_be(:non_member_user) { create(:user) }

  let_it_be(:guest) { create(:user, guest_of: [private_project, public_project]) }
  let_it_be(:guest_author) { create(:user, guest_of: [private_project, public_project]) }
  let_it_be(:reporter) { create(:user, reporter_of: [private_project, public_project]) }

  let_it_be(:group_guest) { create(:user, guest_of: [private_group, public_group]) }
  let_it_be(:group_guest_author) { create(:user, guest_of: [private_group, public_group]) }
  let_it_be(:group_reporter) { create(:user, reporter_of: [private_group, public_group]) }

  def permissions(user, work_item)
    described_class.new(user, work_item)
  end

  context 'with project level work items' do
    shared_examples 'checks abilities for project level work items' do
      it 'checks guest abilities' do
        # allowed
        expect(permissions(guest, not_persisted_project_work_item)).to be_allowed(
          :read_work_item, :read_issue, :read_note, :admin_parent_link, :set_work_item_metadata,
          :admin_work_item_link, :create_note
        )
        expect(permissions(guest, project_work_item)).to be_allowed(
          :read_work_item, :read_issue, :read_note, :admin_parent_link, :admin_work_item_link, :create_note
        )
        expect(permissions(guest_author, authored_project_work_item)).to be_allowed(
          :read_work_item, :read_issue, :read_note, :update_work_item, :delete_work_item, :admin_parent_link,
          :admin_work_item_link, :create_note
        )
        expect(permissions(guest_author, authored_project_confidential_work_item)).to be_allowed(
          :read_work_item, :read_issue, :read_note, :update_work_item, :delete_work_item, :admin_parent_link,
          :admin_work_item_link, :create_note
        )

        # disallowed
        expect(permissions(guest, project_work_item)).to be_disallowed(
          :admin_work_item, :update_work_item, :delete_work_item, :set_work_item_metadata
        )
        expect(permissions(guest, project_confidential_work_item)).to be_disallowed(
          :read_work_item, :read_issue, :read_note, :admin_work_item, :update_work_item, :delete_work_item,
          :set_work_item_metadata, :create_note
        )
        expect(permissions(guest_author, authored_project_work_item)).to be_disallowed(
          :admin_work_item, :set_work_item_metadata
        )
        expect(permissions(guest_author, authored_project_confidential_work_item)).to be_disallowed(
          :admin_work_item, :set_work_item_metadata
        )
      end

      it 'checks reporter abilities' do
        # allowed
        expect(permissions(reporter, project_work_item)).to be_allowed(
          :read_work_item, :read_issue, :read_note, :admin_work_item, :update_work_item, :admin_parent_link,
          :set_work_item_metadata, :admin_work_item_link, :create_note
        )
        expect(permissions(reporter, project_confidential_work_item)).to be_allowed(:read_work_item, :read_issue,
          :read_note, :admin_work_item, :update_work_item, :admin_parent_link, :set_work_item_metadata,
          :admin_work_item_link, :create_note
        )

        # disallowed
        expect(permissions(reporter, project_work_item)).to be_disallowed(:delete_work_item)
        expect(permissions(reporter, project_confidential_work_item)).to be_disallowed(:delete_work_item)
      end

      it 'checks group reporter abilities' do
        # allowed
        expect(permissions(group_reporter, project_work_item)).to be_allowed(
          :read_work_item, :read_issue, :read_note, :admin_work_item, :update_work_item, :admin_parent_link,
          :set_work_item_metadata, :admin_work_item_link, :create_note
        )
        expect(permissions(group_reporter, project_confidential_work_item)).to be_allowed(:read_work_item,
          :read_issue, :read_note, :admin_work_item, :update_work_item, :admin_parent_link, :set_work_item_metadata,
          :admin_work_item_link, :create_note
        )

        # disallowed
        expect(permissions(group_reporter, project_work_item)).to be_disallowed(:delete_work_item)
        expect(permissions(group_reporter, project_confidential_work_item)).to be_disallowed(:delete_work_item)
      end
    end

    context 'with private project' do
      let(:project_work_item) { create(:work_item, project: private_project) }
      let(:project_confidential_work_item) { create(:work_item, confidential: true, project: private_project) }
      let(:authored_project_work_item) { create(:work_item, project: private_project, author: guest_author) }
      let(:authored_project_confidential_work_item) { create(:work_item, confidential: true, project: private_project, author: guest_author) }
      let(:not_persisted_project_work_item) { build(:work_item, project: private_project) }

      it_behaves_like 'checks abilities for project level work items'

      it 'checks non-member abilities' do
        # disallowed
        expect(permissions(non_member_user, project_work_item)).to be_disallowed(
          :read_work_item, :read_issue, :read_note, :admin_work_item, :update_work_item, :delete_work_item,
          :admin_parent_link, :admin_work_item_link, :create_note
        )
        expect(permissions(non_member_user, project_confidential_work_item)).to be_disallowed(
          :read_work_item, :read_issue, :read_note, :admin_work_item, :update_work_item, :delete_work_item,
          :admin_parent_link, :admin_work_item_link, :create_note
        )
      end
    end

    context 'with public project' do
      let(:project_work_item) { create(:work_item, project: public_project) }
      let(:project_confidential_work_item) { create(:work_item, confidential: true, project: public_project) }
      let(:authored_project_work_item) { create(:work_item, project: private_project, author: guest_author) }
      let(:authored_project_confidential_work_item) { create(:work_item, confidential: true, project: private_project, author: guest_author) }
      let(:not_persisted_project_work_item) { build(:work_item, project: public_project) }

      it_behaves_like 'checks abilities for project level work items'

      it 'checks non-member abilities' do
        # allowed
        expect(permissions(non_member_user, project_work_item)).to be_allowed(
          :read_work_item, :read_issue, :read_note, :create_note
        )

        # disallowed
        expect(permissions(non_member_user, project_work_item)).to be_disallowed(
          :admin_work_item, :update_work_item, :delete_work_item,
          :admin_parent_link, :admin_work_item_link
        )
        expect(permissions(non_member_user, project_confidential_work_item)).to be_disallowed(
          :read_work_item, :read_issue, :read_note, :admin_work_item, :update_work_item, :delete_work_item,
          :admin_parent_link, :admin_work_item_link, :create_note
        )
      end
    end
  end

  context 'with group level work items' do
    shared_examples 'abilities without group level work items license' do
      context 'without group level work items license' do
        before do
          stub_licensed_features(epics: false)
        end

        it 'checks project guest abilities' do
          # disallowed
          expect(permissions(guest, not_persisted_work_item)).to be_disallowed(
            :read_work_item, :read_issue, :read_note, :admin_work_item, :update_work_item, :delete_work_item,
            :admin_parent_link, :set_work_item_metadata, :admin_work_item_link, :create_note
          )
          expect(permissions(guest, work_item)).to be_disallowed(
            :read_work_item, :read_issue, :read_note, :admin_work_item, :update_work_item, :delete_work_item,
            :admin_parent_link, :set_work_item_metadata, :admin_work_item_link, :create_note
          )
          expect(permissions(guest, confidential_work_item)).to be_disallowed(
            :read_work_item, :read_issue, :read_note, :admin_work_item, :update_work_item, :delete_work_item,
            :admin_parent_link, :set_work_item_metadata, :admin_work_item_link, :create_note
          )
        end

        it 'checks project reporter abilities' do
          # disallowed
          expect(permissions(reporter, work_item)).to be_disallowed(
            :read_work_item, :read_issue, :read_note, :admin_work_item, :update_work_item, :delete_work_item,
            :admin_parent_link, :set_work_item_metadata, :admin_work_item_link, :create_note
          )
          expect(permissions(reporter, confidential_work_item)).to be_disallowed(
            :read_work_item, :read_issue, :read_note, :admin_work_item, :update_work_item, :delete_work_item,
            :admin_parent_link, :set_work_item_metadata, :admin_work_item_link, :create_note
          )
        end

        it 'checks group guest abilities' do
          # disallowed
          expect(permissions(group_guest, work_item)).to be_disallowed(
            :read_work_item, :read_issue, :read_note, :admin_work_item, :update_work_item, :delete_work_item,
            :admin_parent_link, :set_work_item_metadata, :admin_work_item_link, :create_note
          )
          expect(permissions(group_guest, confidential_work_item)).to be_disallowed(
            :read_work_item, :read_issue, :read_note, :admin_work_item, :update_work_item, :delete_work_item,
            :admin_parent_link, :set_work_item_metadata, :admin_work_item_link, :create_note
          )
          expect(permissions(group_guest_author, authored_work_item)).to be_disallowed(
            :read_work_item, :read_issue, :read_note, :admin_work_item, :update_work_item, :delete_work_item,
            :admin_parent_link, :set_work_item_metadata, :admin_work_item_link, :create_note
          )
          expect(permissions(group_guest_author, authored_confidential_work_item)).to be_disallowed(
            :read_work_item, :read_issue, :read_note, :admin_work_item, :update_work_item, :delete_work_item,
            :admin_parent_link, :set_work_item_metadata, :admin_work_item_link, :create_note
          )
        end

        it 'checks group reporter abilities' do
          # disallowed
          expect(permissions(group_reporter, work_item)).to be_disallowed(
            :read_work_item, :read_issue, :read_note, :admin_work_item, :update_work_item, :delete_work_item,
            :admin_parent_link, :set_work_item_metadata, :admin_work_item_link, :create_note
          )
          expect(permissions(group_reporter, confidential_work_item)).to be_disallowed(
            :read_work_item, :read_issue, :read_note, :admin_work_item, :update_work_item, :delete_work_item,
            :admin_parent_link, :set_work_item_metadata, :admin_work_item_link, :create_note
          )
        end
      end
    end

    shared_examples 'abilities with group level work items license' do
      context 'with group level work items license', if: Gitlab.ee? do
        before do
          stub_licensed_features(epics: true)
        end

        it 'checks project guest abilities' do
          # allowed
          expect(permissions(guest, not_persisted_work_item)).to be_allowed(
            :read_work_item, :read_issue, :read_note, :create_note)
          expect(permissions(guest, work_item)).to be_allowed(
            :read_work_item, :read_issue, :read_note, :create_note)

          # disallowed
          expect(permissions(guest, not_persisted_work_item)).to be_disallowed(
            :admin_work_item, :update_work_item, :delete_work_item, :admin_parent_link, :set_work_item_metadata,
            :admin_work_item_link
          )
          expect(permissions(guest, work_item)).to be_disallowed(
            :admin_work_item, :update_work_item, :delete_work_item, :admin_parent_link, :set_work_item_metadata,
            :admin_work_item_link
          )
          expect(permissions(guest, confidential_work_item)).to be_disallowed(
            :read_work_item, :read_issue, :read_note, :admin_work_item, :update_work_item, :admin_parent_link,
            :set_work_item_metadata, :admin_work_item_link, :create_note
          )
        end

        it 'checks project reporter abilities' do
          # allowed
          expect(permissions(reporter, work_item)).to be_allowed(
            :read_work_item, :read_issue, :read_note, :create_note
          )

          # disallowed
          expect(permissions(reporter, work_item)).to be_disallowed(
            :admin_work_item, :update_work_item, :delete_work_item, :admin_parent_link, :set_work_item_metadata,
            :admin_work_item_link
          )
          expect(permissions(reporter, confidential_work_item)).to be_disallowed(
            :read_work_item, :read_issue, :read_note, :admin_work_item, :update_work_item, :admin_parent_link,
            :set_work_item_metadata, :admin_work_item_link, :create_note
          )
        end

        it 'checks group guest abilities' do
          # allowed
          expect(permissions(group_guest, not_persisted_work_item)).to be_allowed(
            :read_work_item, :read_issue, :read_note, :admin_parent_link, :set_work_item_metadata, :admin_work_item_link,
            :create_note
          )
          expect(permissions(group_guest, work_item)).to be_allowed(
            :read_work_item, :read_issue, :read_note, :admin_parent_link, :admin_work_item_link, :create_note
          )
          expect(permissions(group_guest_author, authored_work_item)).to be_allowed(
            :read_work_item, :read_issue, :read_note, :update_work_item, :delete_work_item, :admin_parent_link,
            :admin_work_item_link, :create_note
          )
          expect(permissions(group_guest_author, authored_confidential_work_item)).to be_allowed(
            :read_work_item, :read_issue, :read_note, :update_work_item, :delete_work_item, :admin_parent_link,
            :admin_work_item_link, :create_note
          )

          # disallowed
          expect(permissions(group_guest, work_item)).to be_disallowed(
            :admin_work_item, :update_work_item, :delete_work_item, :set_work_item_metadata
          )
          expect(permissions(group_guest, confidential_work_item)).to be_disallowed(
            :read_work_item, :read_issue, :read_note, :admin_work_item, :update_work_item, :delete_work_item,
            :set_work_item_metadata, :create_note
          )
          expect(permissions(group_guest_author, authored_work_item)).to be_disallowed(
            :admin_work_item, :set_work_item_metadata
          )
          expect(permissions(group_guest_author, authored_confidential_work_item)).to be_disallowed(
            :admin_work_item, :set_work_item_metadata
          )
        end

        it 'checks group reporter abilities' do
          # allowed
          expect(permissions(group_reporter, work_item)).to be_allowed(
            :read_work_item, :read_issue, :read_note, :admin_work_item, :update_work_item, :admin_parent_link,
            :set_work_item_metadata, :admin_work_item_link, :create_note
          )
          expect(permissions(group_reporter, confidential_work_item)).to be_allowed(
            :read_work_item, :read_issue, :read_note, :admin_work_item, :update_work_item, :admin_parent_link,
            :set_work_item_metadata, :admin_work_item_link, :create_note
          )

          # disallowed
          expect(permissions(group_reporter, work_item)).to be_disallowed(:delete_work_item)
          expect(permissions(group_reporter, confidential_work_item)).to be_disallowed(:delete_work_item)
        end
      end
    end

    context 'with private group' do
      let(:work_item) { create(:work_item, :group_level, namespace: private_group) }
      let(:confidential_work_item) { create(:work_item, :group_level, confidential: true, namespace: private_group) }
      let(:authored_work_item) { create(:work_item, :group_level, namespace: private_group, author: group_guest_author) }
      let(:authored_confidential_work_item) { create(:work_item, :group_level, confidential: true, namespace: private_group, author: group_guest_author) }
      let(:not_persisted_work_item) { build(:work_item, :group_level, namespace: private_group) }

      it_behaves_like 'abilities without group level work items license'
      it_behaves_like 'abilities with group level work items license'

      context 'without group level work items license' do
        before do
          stub_licensed_features(epics: false)
        end

        it 'checks non-member abilities' do
          # disallowed
          expect(permissions(non_member_user, work_item)).to be_disallowed(
            :read_work_item, :read_issue, :read_note, :admin_work_item, :update_work_item, :delete_work_item,
            :admin_parent_link, :set_work_item_metadata, :admin_work_item_link, :create_note
          )
          expect(permissions(non_member_user, confidential_work_item)).to be_disallowed(
            :read_work_item, :read_issue, :read_note, :admin_work_item, :update_work_item, :delete_work_item,
            :admin_parent_link, :set_work_item_metadata, :admin_work_item_link, :create_note
          )
        end
      end

      context 'with group level work items license', if: Gitlab.ee? do
        before do
          stub_licensed_features(epics: true)
        end

        it 'checks non-member abilities' do
          # disallowed
          expect(permissions(non_member_user, work_item)).to be_disallowed(
            :read_work_item, :read_issue, :read_note, :admin_work_item, :update_work_item, :delete_work_item,
            :admin_parent_link, :set_work_item_metadata, :admin_work_item_link, :create_note
          )
          expect(permissions(non_member_user, confidential_work_item)).to be_disallowed(
            :read_work_item, :read_issue, :read_note, :admin_work_item, :update_work_item, :delete_work_item,
            :admin_parent_link, :set_work_item_metadata, :admin_work_item_link, :create_note
          )
        end
      end
    end

    context 'with public group' do
      let(:work_item) { create(:work_item, :group_level, namespace: public_group) }
      let(:confidential_work_item) { create(:work_item, :group_level, confidential: true, namespace: public_group) }
      let(:authored_work_item) { create(:work_item, :group_level, namespace: public_group, author: group_guest_author) }
      let(:authored_confidential_work_item) { create(:work_item, :group_level, confidential: true, namespace: public_group, author: group_guest_author) }
      let(:not_persisted_work_item) { build(:work_item, :group_level, namespace: public_group) }

      it_behaves_like 'abilities without group level work items license'
      it_behaves_like 'abilities with group level work items license'

      context 'without group level work items license' do
        before do
          stub_licensed_features(epics: false)
        end

        it 'checks non-member abilities' do
          # disallowed
          expect(permissions(non_member_user, work_item)).to be_disallowed(
            :read_work_item, :read_issue, :read_note, :admin_work_item, :update_work_item, :delete_work_item,
            :admin_parent_link, :set_work_item_metadata, :admin_work_item_link, :create_note
          )
          expect(permissions(non_member_user, confidential_work_item)).to be_disallowed(
            :read_work_item, :read_issue, :read_note, :admin_work_item, :update_work_item, :delete_work_item,
            :admin_parent_link, :set_work_item_metadata, :admin_work_item_link, :create_note
          )
        end
      end

      context 'with group level work items license', if: Gitlab.ee? do
        before do
          stub_licensed_features(epics: true)
        end

        it 'checks non-member abilities' do
          # allowed
          expect(permissions(non_member_user, work_item)).to be_allowed(
            :read_work_item, :read_issue, :read_note, :create_note
          )

          # disallowed
          expect(permissions(non_member_user, work_item)).to be_disallowed(
            :admin_work_item, :update_work_item, :delete_work_item, :admin_parent_link, :set_work_item_metadata,
            :admin_work_item_link
          )
          expect(permissions(non_member_user, confidential_work_item)).to be_disallowed(
            :read_work_item, :read_issue, :read_note, :admin_work_item, :update_work_item, :delete_work_item,
            :admin_parent_link, :set_work_item_metadata, :admin_work_item_link, :create_note
          )
        end
      end
    end
  end
end
# rubocop:enable Layout/LineLength
