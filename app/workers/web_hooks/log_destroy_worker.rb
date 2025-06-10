# frozen_string_literal: true

module WebHooks
  class LogDestroyWorker
    include ApplicationWorker

    DestroyError = Class.new(StandardError)

    data_consistency :always
    feature_category :not_owned # rubocop:todo Gitlab/AvoidFeatureCategoryNotOwned -- feature category removed in https://gitlab.com/gitlab-com/www-gitlab-com/-/merge_requests/139669
    urgency :low

    idempotent!

    def perform(params = {})
      hook_id = params['hook_id']
      return unless hook_id

      result = ::WebHooks::LogDestroyService.new(hook_id).execute

      result.track_and_raise_exception(as: DestroyError, web_hook_id: hook_id)
    end
  end
end
