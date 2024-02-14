# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Organizations::OrganizationAssociationCounter, feature_category: :cell do
  let_it_be(:organization) { create(:organization) }
  let_it_be(:owner) { create(:organization_user, :owner, organization: organization) }

  let(:current_user) { owner.user }
  let(:finder) { described_class.new(organization: organization, current_user: current_user) }

  before_all do
    create_pair(:organization_user, organization: organization)
    create_pair(:project, :small_repo, organization: organization)
    create_pair(:group, organization: organization)

    create(:organization_user)
    create(:project, :small_repo)
    create(:group)
  end

  subject(:result) { finder.execute }

  describe '#execute' do
    context 'when user is not owner of the organization' do
      let(:current_user) { create(:user) }

      it { is_expected.to be_empty }
    end

    context 'when organization is nil' do
      let(:organization) { nil }

      it { is_expected.to be_empty }
    end

    context 'when user is owner of the organization' do
      it 'returns correct counts' do
        expect(result).to match(a_hash_including({
          groups: 2,
          projects: 2,
          users: 5
        }))
      end
    end
  end
end
