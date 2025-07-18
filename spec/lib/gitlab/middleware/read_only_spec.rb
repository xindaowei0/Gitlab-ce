# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Middleware::ReadOnly, :geo, feature_category: :geo_replication do
  include DisallowRequestMatchers

  context 'when database is read-only' do
    include_context 'with a mocked GitLab instance'

    before do
      allow(Gitlab::Database).to receive(:read_only?) { true }
    end

    context 'when the instance is not in maintenance mode' do
      before do
        stub_maintenance_mode_setting(false)
      end

      it_behaves_like 'write access for a read-only GitLab instance'
    end

    context 'when the instance is in maintenance mode' do
      before do
        stub_maintenance_mode_setting(true)
      end

      context 'when the content type is a text/plain' do
        let(:fake_app) { ->(_env) { [200, { 'Content-Type' => 'text/plain' }, ['OK']] } }
        let(:response) { request.patch('/test_request') }

        it 'redirect with maintenance mode error message' do
          expect(Gitlab::AppLogger).to receive(:error).with('GitLab is undergoing maintenance')

          expect(response).to be_redirect
          expect(readonly_middleware).to have_maintenance_mode_message
        end
      end

      context 'when the content type is application/json' do
        let(:fake_app) { ->(_env) { [200, { 'Content-Type' => 'application/json' }, ['OK']] } }
        let(:response) { request.patch('/test_request', { 'CONTENT_TYPE' => 'application/json' }) }

        it 'returns 503 with maintenance mode error message' do
          expect(Gitlab::AppLogger).to receive(:error).with('GitLab is undergoing maintenance')

          expect(response).to have_maintenance_mode_message_json
          expect(response).to be_server_error
        end

        context 'when custom maintenance mode message is configured' do
          let(:custom_message) { 'GitLab is currently under maintenance, please try again later.' }

          before do
            stub_application_setting(maintenance_mode_message: custom_message)
          end

          it 'returns 503 with the custom maintenance mode error message' do
            expect(Gitlab::AppLogger).to receive(:error).with(custom_message)

            expect(response).to have_maintenance_mode_message_json(custom_message)
            expect(response).to be_server_error
          end
        end
      end
    end
  end
end
