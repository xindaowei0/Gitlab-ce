# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Middleware::Organizations::Current, feature_category: :cell do
  let(:headers) { {} }
  let(:path) { '/' }
  let_it_be(:organization) { create(:organization) }

  subject(:perform_request) do
    app = ->(env) { [200, env, 'app'] }
    middleware = described_class.new(app)
    Rack::MockRequest.new(middleware).get(path, headers)
  end

  before_all do
    create(:organization) # prove we are really being selective for the organization finder
  end

  after do
    Current.reset
  end

  it 'does not set the organization' do
    perform_request

    expect(Current.organization).to be_nil
  end

  context 'when a path is routable' do
    let_it_be(:group) { create(:group, organization: create(:organization)) }
    let_it_be(:sub_group) { create(:group, parent: group, organization: create(:organization)) }
    let_it_be(:sub_sub_group) { create(:group, parent: sub_group, organization: create(:organization)) }
    let(:path) { "/#{sub_group.full_path}/some/more/specific/url" }

    it 'sets the organization' do
      perform_request

      expect(Current.organization).not_to eq(group.organization)
      expect(Current.organization).not_to eq(sub_sub_group.organization)

      expect(Current.organization).to eq(sub_group.organization)
    end
  end
end
