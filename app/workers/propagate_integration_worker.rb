# frozen_string_literal: true

class PropagateIntegrationWorker
  include ApplicationWorker

  data_consistency :always
  sidekiq_options retry: 3
  feature_category :not_owned # rubocop:todo Gitlab/AvoidFeatureCategoryNotOwned -- feature category removed in https://gitlab.com/gitlab-com/www-gitlab-com/-/merge_requests/139669
  loggable_arguments 1
  urgency :low

  idempotent!

  def perform(integration_id)
    integration = Integration.find_by_id(integration_id)
    return unless integration
    return if integration.project_level?

    ::Integrations::PropagateService.new(integration).execute
  end
end
