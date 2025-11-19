# frozen_string_literal: true

RSpec.shared_examples 'a resource that has roles' do |resource_type|
  let_it_be(:user) { create(:user) }
  let_it_be(:admin) { create(:admin) }
  let_it_be(:resource) { create(resource_type) } # rubocop: disable Rails/SaveBang -- there is no create! method in FactoryBot

  before_all do
    resource.add_member(user, :reporter)
  end

  describe '#can_assign_role?' do
    subject(:can_assign_role) { resource.can_assign_role?(user, access_level) }

    context 'when the access_level is nil' do
      let(:access_level) { nil }

      it 'returns true' do
        expect(can_assign_role).to be(true)
      end
    end

    context "when the current user's role encompasses the role being assigned" do
      let(:access_level) { Gitlab::Access::GUEST }

      it { is_expected.to be(true) }
    end

    context "when the current user's role does not encompass the role being assigned" do
      let(:access_level) { Gitlab::Access::MAINTAINER }

      it 'returns false' do
        expect(can_assign_role).to be(false)
      end

      context 'when the current user is admin', :enable_admin_mode do
        let(:user) { admin }

        it 'returns true' do
          expect(can_assign_role).to be(true)
        end
      end
    end
  end

  describe '#custom_role_abilities_too_high?' do
    let(:member_role_id) { nil }

    subject(:custom_role_abilities_too_high?) do
      resource.custom_role_abilities_too_high?(current_user: user, target_member_role_id: member_role_id)
    end

    context 'for custom roles assignement' do
      let_it_be(:member_role_current_user) do
        create(:member_role, :maintainer, admin_merge_request: true, namespace: resource.root_ancestor)
      end

      let_it_be(:member_role_less_abilities) do
        create(:member_role, :guest, admin_merge_request: true, namespace: resource.root_ancestor)
      end

      let_it_be(:member_role_more_abilities) do
        create(:member_role, :guest, admin_merge_request: true, admin_push_rules: true, remove_project: true,
          namespace: resource.root_ancestor)
      end

      before_all do
        current_member = resource.add_maintainer(user)
        current_member.update!(member_role: member_role_current_user)
      end

      before do
        stub_licensed_features(custom_roles: true)
      end

      context 'with the same custom role as current user has' do
        let(:member_role_id) { member_role_current_user.id }

        it 'allows role assignement' do
          expect(custom_role_abilities_too_high?).to be(false)
        end
      end

      context "with custom role abilities included in the current user's base access" do
        let(:member_role_included_abilities) do
          create(:member_role, :guest, admin_merge_request: true, admin_push_rules: true,
            namespace: resource.root_ancestor)
        end

        let(:member_role_id) { member_role_included_abilities.id }

        it 'allows role assignement' do
          expect(custom_role_abilities_too_high?).to be(false)
        end
      end

      context 'with the custom role having less abilities than current user has' do
        let(:member_role_id) { member_role_less_abilities.id }

        it 'returns false' do
          expect(custom_role_abilities_too_high?).to be(false)
        end
      end

      context 'with the custom role having more abilities than current user has' do
        let(:member_role_id) { member_role_more_abilities.id }

        it 'returns true' do
          expect(custom_role_abilities_too_high?).to be(true)
        end

        context 'when current user is an admin', :enable_admin_mode do
          let(:user) { admin }

          it 'returns false' do
            expect(custom_role_abilities_too_high?).to be(false)
          end
        end
      end
    end
  end
end
