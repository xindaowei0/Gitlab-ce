# frozen_string_literal: true

module PersonalAccessTokens
  class ExpiringWorker # rubocop:disable Scalability/IdempotentWorker
    include ApplicationWorker
    include Gitlab::Utils::StrongMemoize

    data_consistency :always

    include CronjobQueue

    feature_category :system_access

    MAX_TOKENS = 100
    BATCH_SIZE = 100 # For the worker is timing out with a bigger batch size
    # https://gitlab.com/gitlab-org/gitlab/-/issues/432518

    def perform(*args)
      limit_date = PersonalAccessToken::DAYS_TO_EXPIRE.days.from_now.to_date

      # rubocop: disable CodeReuse/ActiveRecord
      # We need to specify batch size to avoid timing out of worker
      User.non_bot_with_expiring_and_not_notified_personal_access_tokens(limit_date)
      .find_each(batch_size: BATCH_SIZE) do |user|
        with_context(user: user) do
          expiring_user_tokens = user.personal_access_tokens
          .without_impersonation.expiring_and_not_notified(limit_date)

          # We never materialise the token instances. We need the names to mention them in the
          # email. Later we trigger an update query on the entire relation, not on individual instances.
          token_names = expiring_user_tokens.limit(MAX_TOKENS).pluck(:name)
          # We're limiting to 100 tokens so we avoid loading too many tokens into memory.
          # At the time of writing this would only affect 69 users on GitLab.com

          # rubocop: enable CodeReuse/ActiveRecord
          deliver_user_notifications(token_names, user)

          expiring_user_tokens.each_batch do |expiring_tokens|
            expiring_tokens.update_all(expire_notification_delivered: true)
          end
        end
      end

      # rubocop: disable CodeReuse/ActiveRecord
      # We need to specify batch size to avoid timing out of worker
      PersonalAccessToken.project_access_token.without_impersonation.expiring_and_not_notified(limit_date)
      .preload_resource.find_each(batch_size: BATCH_SIZE) do |token|
        # rubocop: enable CodeReuse/ActiveRecord

        bot_user = token.user
        deliver_bot_notifications(token.name, bot_user)
        execute_web_hooks(token, bot_user)

        token.update(expire_notification_delivered: true)
      end
    end

    private

    def deliver_bot_notifications(token_name, user)
      notification_service.resource_access_tokens_about_to_expire(user, token_name)

      Gitlab::AppLogger.info(
        message: "Notifying Bot User resource owners about expiring tokens",
        class: self.class,
        user_id: user.id
      )
    end

    def deliver_user_notifications(token_names, user)
      notification_service.access_token_about_to_expire(user, token_names)

      Gitlab::AppLogger.info(
        message: "Notifying User about expiring tokens",
        class: self.class,
        user_id: user.id
      )
    end

    def execute_web_hooks(token, bot_user)
      resource = bot_user.projects&.first || bot_user.groups&.first

      return if resource.is_a?(Project) && !resource.has_active_hooks?(:resource_access_token_hooks)
      return unless ::Feature.enabled?(:access_tokens_webhooks, resource)

      hook_data = Gitlab::DataBuilder::ResourceAccessToken.build(token, :expiring, bot_user, resource)
      resource.execute_hooks(hook_data, :resource_access_token_hooks)
    end

    def notification_service
      NotificationService.new
    end
    strong_memoize_attr :notification_service
  end
end
