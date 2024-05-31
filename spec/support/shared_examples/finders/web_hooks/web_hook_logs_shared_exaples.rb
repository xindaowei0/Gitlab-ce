# frozen_string_literal: true

RSpec.shared_examples WebHooks::WebHookLogsFinder do |entity_type|
  describe "#execute" do
    context 'when unauthorized user' do
      let(:web_hook_log) { create(:web_hook_log, web_hook: web_hook) }

      it 'returns empty array' do
        expect(described_class.new(web_hook, user, entity_type).execute).to be_blank
      end
    end

    context 'when authorized user' do
      let(:log_200) { create(:web_hook_log, web_hook: web_hook) }

      before do
        group.add_owner(user)
      end

      it 'returns web hook logs' do
        expect(described_class.new(web_hook, user, entity_type).execute).to match_array([log_200])
      end

      context 'when filter by status_code' do
        let(:log_400) { create(:web_hook_log, web_hook: web_hook, response_status: 400) }

        it 'returns web hook logs with status code 200' do
          expect(described_class.new(web_hook, user, entity_type,
            { status: ['200'] }).execute).to match_array([log_200])
        end

        context 'when filter by status_code string' do
          let(:log_400) { create(:web_hook_log, web_hook: web_hook, response_status: 400) }
          let(:log_404) { create(:web_hook_log, web_hook: web_hook, response_status: 404) }
          let(:log_500) { create(:web_hook_log, web_hook: web_hook, response_status: 500) }
          let(:log_502) { create(:web_hook_log, web_hook: web_hook, response_status: 502) }

          it 'returns web hook logs with status code 200..299' do
            expect(described_class.new(web_hook, user, entity_type,
              { status: ['successful'] }).execute).to match_array([log_200])
          end

          it 'returns web hook logs with status code 400..499' do
            expect(described_class.new(web_hook, user, entity_type,
              { status: ['client_failure'] }).execute).to match_array([log_400, log_404])
          end

          it 'returns web hook logs with status code 500..599' do
            expect(described_class.new(web_hook, user, entity_type,
              { status: ['server_failure'] }).execute).to match_array([log_500, log_502])
          end
        end
      end
    end
  end
end
