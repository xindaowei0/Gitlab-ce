# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::SidekiqMiddleware::Identity::Passthrough, :request_store, feature_category: :system_access do
  let(:worker) { Class.new }
  let(:job) { { 'jid' => 123 } }
  let(:queue) { 'test_queue' }

  subject(:middleware) { described_class.new }

  describe '#call' do
    context 'when composite identity has not been linked' do
      it 'does not modify job payload' do
        expect { |b| middleware.call(worker, job, queue, nil, &b) }.to yield_control

        expect(job[::Gitlab::Auth::Identity::COMPOSITE_IDENTITY_SIDEKIQ_ARG]).to be_nil
      end
    end
  end
end
