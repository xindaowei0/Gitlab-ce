# frozen_string_literal: true

module QA
  context 'Manage', :docker do
    describe 'Project Webhooks' do
      let(:name) { "calls-counter-api-service" }

      after do
        Service::Runner.new(name).remove!
      end

      it 'project calls webhooks on specified events' do
        Runtime::Browser.visit(:gitlab, Page::Main::Login)
        Page::Main::Login.act { sign_in_using_credentials }

        Service::Webhook.new(name).tap(&:run!)
      end
    end
  end
end
