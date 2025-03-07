# frozen_string_literal: true

require 'spec_helper'

RSpec.describe GitlabSchema.types['ActivityStream'], feature_category: :user_profile do
  include GraphqlHelpers

  let_it_be(:current_user) { create(:user) }
  let_it_be(:other_user) { create(:user) }
  let_it_be(:project) { create(:project) }

  before_all do
    project.add_developer(current_user)
  end

  specify { expect(described_class.graphql_name).to eq('ActivityStream') }

  specify { expect(described_class).to require_graphql_authorizations(:read_user_profile) }

  it 'exposes the expected fields' do
    expected_fields = %i[followed_users_activity]

    expect(described_class).to have_graphql_fields(*expected_fields)
  end

  describe "#followed_users_activity" do
    let(:finder) { instance_double(UserRecentEventsFinder) }
    let(:scope) { current_user.followees }
    let(:filter) { EventFilter.new('ALL') }
    let(:params) { { limit: 20 } }

    it 'calls UserRecentEventsFinder' do
      expect(UserRecentEventsFinder).to receive(:new).with(current_user, scope, filter, params).and_return(finder)
      expect(finder).to receive(:execute)

      resolve_field(:followed_users_activity, current_user, ctx: { current_user: current_user })
    end
  end
end
