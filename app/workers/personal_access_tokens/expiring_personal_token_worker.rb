# frozen_string_literal: true

module PersonalAccessTokens # rubocop:disable Gitlab/BoundedContexts -- continuing pattern from legacy ExpiringWorker
  class ExpiringPersonalTokenWorker # rubocop:disable Scalability/IdempotentWorker -- copied from legacy ExpiringWorker
    include ApplicationWorker
    include Gitlab::Utils::StrongMemoize

    data_consistency :always # rubocop:disable SidekiqLoadBalancing/WorkerDataConsistency -- continuing pattern from legacy ExpiringWorker

    include CronjobQueue

    feature_category :system_access

    MAX_TOKENS = 100

    # For the worker is timing out with a bigger batch size
    # https://gitlab.com/gitlab-org/gitlab/-/issues/432518
    BATCH_SIZE = 100

    def perform
      # if feature is not enabled, use classic ExpiringWorker instead of this worker
      return unless Feature.enabled?(:expiring_pats_30d_60d_notifications, :instance)

      PersonalAccessToken::NOTIFICATION_INTERVALS.each_key do |interval|
        process_user_tokens(interval)
      end
    end

    private

    # rubocop: disable CodeReuse/ActiveRecord -- We need to specify batch size to avoid timing out of worker
    def process_user_tokens(interval = :seven_days)
      loop do
        user_ids = base_scope(interval).distinct(:user_id).limit(BATCH_SIZE).pluck(:user_id)

        break if user_ids.empty?

        users = User.id_in(user_ids).with_personal_access_tokens_expiring_soon

        users.each do |user|
          with_context(user: user) do
            process_user(user, interval)
          end
        end
      end
    end

    def process_user(user, interval)
      expiring_user_tokens = base_scope(interval).where(user_id: user.id)

      # We never materialise the token instances. We need the names to mention them in the
      # email. Later we trigger an update query on the entire relation, not on individual instances.
      token_names = expiring_user_tokens.limit(MAX_TOKENS).pluck(:name)
      # We're limiting to 100 tokens so we avoid loading too many tokens into memory.
      # At the time of writing this would only affect 69 users on GitLab.com

      interval_days = PersonalAccessToken.notification_interval(interval)
      deliver_user_notifications(user, token_names, days_to_expire: interval_days)

      notification_attribute = "#{interval}_notification_sent_at"
      updated_attrs = { notification_attribute => Time.current }
      updated_attrs[:expire_notification_delivered] = true if interval == :seven_days
      expiring_user_tokens.update_all(updated_attrs)
    end

    def deliver_user_notifications(user, token_names, params = {})
      notification_service.access_token_about_to_expire(user, token_names, params)
    end

    def log_exception(ex, user)
      Gitlab::AppLogger.error(
        message: 'Failed to send notification about expiring resource access tokens',
        'exception.message': ex.message,
        'exception.class': ex.class.name,
        class: self.class,
        user_id: user.id
      )
    end

    def notification_service
      NotificationService.new
    end
    strong_memoize_attr :notification_service

    def base_scope(expiring_date)
      PersonalAccessToken
       .scope_for_notification_interval(expiring_date)
       .owner_is_human
    end
    # rubocop: enable CodeReuse/ActiveRecord
  end
end
