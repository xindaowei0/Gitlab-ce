# frozen_string_literal: true

module Pages
  class ResetPagesDefaultDomainRedirectWorker
    include Gitlab::EventStore::Subscriber

    data_consistency :always
    feature_category :pages
    idempotent!

    def handle_event(event)
      project = Project.find_by_id(event.data['project_id'])

      return unless project.project_setting.pages_default_domain_redirect
      return unless event.data['domain'] == project.project_setting.pages_default_domain_redirect

      project.project_setting.update!(pages_default_domain_redirect: nil)
    end
  end
end
