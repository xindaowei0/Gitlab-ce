# frozen_string_literal: true

require 'spec_helper'
require 'net/http'

RSpec.describe Gitlab::HTTP_V2::NetHttpAdapter, feature_category: :not_owned do # rubocop:todo RSpec/FeatureCategory -- feature category removed in https://gitlab.com/gitlab-com/www-gitlab-com/-/merge_requests/139669
  describe '#connect' do
    let(:url) { 'https://example.org' }
    let(:net_http_adapter) { described_class.new(url) }

    subject(:connect) { net_http_adapter.send(:connect) }

    before do
      allow(TCPSocket).to receive(:open).and_return(Socket.new(:INET, :STREAM))
    end

    it 'uses a Gitlab::HTTP_V2::BufferedIo instance as @socket' do
      connect

      expect(net_http_adapter.instance_variable_get(:@socket)).to be_a(Gitlab::HTTP_V2::BufferedIo)
    end
  end
end
