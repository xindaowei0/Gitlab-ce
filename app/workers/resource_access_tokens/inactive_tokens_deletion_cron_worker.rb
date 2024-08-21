# frozen_string_literal: true

module ResourceAccessTokens
  class InactiveTokensDeletionCronWorker
    include ApplicationWorker
    include CronjobQueue
    include Gitlab::Utils::StrongMemoize

    deduplicate :until_executed
    idempotent!
    data_consistency :always # rubocop:disable SidekiqLoadBalancing/WorkerDataConsistency -- This is a cron job
    feature_category :groups_and_projects

    BATCH_SIZE = 1000

    def perform
      PersonalAccessToken.project_access_token.expired_before(cut_off).each_batch(of: BATCH_SIZE) do |tokens|
        DeleteUserWorker.bulk_perform_async_with_contexts(
          tokens,
          arguments_proc: ->(token) { [admin_bot_id, token.user.id, { skip_authorization: true }] },
          context_proc: ->(token) { { user: token.user } }
        )
      end

      PersonalAccessToken.project_access_token.revoked_before(cut_off).each_batch(of: BATCH_SIZE) do |tokens|
        DeleteUserWorker.bulk_perform_async_with_contexts(
          tokens,
          arguments_proc: ->(token) { [admin_bot_id, token.user.id, { skip_authorization: true }] },
          context_proc: ->(token) { { user: token.user } }
        )
      end
    end

    private

    def cut_off
      ApplicationSetting::INACTIVE_RESOURCE_ACCESS_TOKENS_DELETE_AFTER_DAYS.days.ago
    end

    def admin_bot_id
      User.admin_bot&.id
    end
    strong_memoize_attr :admin_bot_id
  end
end
