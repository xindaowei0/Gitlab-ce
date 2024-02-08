# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Middleware::Organizations::Current, feature_category: :cell do
  subject(:perform_request) do
    path = '/'
    app = ->(env) { [200, env, 'app'] }
    middleware = described_class.new(app)
    Rack::MockRequest.new(middleware).get(path)
  end

  context 'with an existing default organization' do
    let_it_be(:organization) { create(:organization, :default) }

    it 'loads the current organization' do
      perform_request

      expect(Current.organization).to eq(organization)
    end
  end

  context 'without an existing default organization' do
    it 'sets the current organization to nil' do
      perform_request

      expect(Current.organization).to eq(nil)
    end
  end
end
