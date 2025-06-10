# frozen_string_literal: true

require 'spec_helper'

RSpec.describe JiraConnect::WorkspaceEntity, feature_category: :not_owned do # rubocop:todo RSpec/FeatureCategory -- feature category removed in https://gitlab.com/gitlab-com/www-gitlab-com/-/merge_requests/139669
  subject(:serializer) { described_class.represent(namespace).as_json }

  let(:namespace) { build_stubbed(:group) }

  it 'contains all necessary elements of the group' do
    expect(serializer[:id]).to eq(namespace.id)
    expect(serializer[:name]).to eq(namespace.name)
    expect(serializer[:avatarUrl]).to eq(namespace.avatar_url)
  end
end
