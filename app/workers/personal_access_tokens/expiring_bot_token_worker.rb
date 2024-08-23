# frozen_string_literal: true

module PersonalAccessTokens # rubocop:disable Gitlab/BoundedContexts -- continuing pattern from legacy ExpiringWorker
  class ExpiringBotTokenWorker # rubocop:disable Scalability/IdempotentWorker -- continuing pattern from legacy ExpiringWorker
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
        process_project_bot_tokens(interval)
      end
    end

    private

    # rubocop: disable CodeReuse/ActiveRecord -- We need to specify batch size to avoid timing out of worker
    def process_project_bot_tokens(interval = :seven_days)
      notifications_delivered = 0
      project_bot_ids_without_resource = []
      project_bot_ids_with_failed_delivery = []

      loop do
        tokens = base_scope(interval)
                   .where.not(user_id: project_bot_ids_without_resource | project_bot_ids_with_failed_delivery)
                   .limit(BATCH_SIZE)

        break if tokens.empty?

        bot_users = User.id_in(tokens.distinct(:user_id).pluck(:user_id)).with_personal_access_tokens_and_resources

        bot_users.each do |project_bot|
          case process_bot_user(project_bot, interval)
          when :no_resource
            project_bot_ids_without_resource << project_bot.id
          when :failed_delivery
            project_bot_ids_with_failed_delivery << project_bot.id
          end
        end

        tokens_with_delivered_notifications =
          tokens
            .where.not(user_id: project_bot_ids_without_resource | project_bot_ids_with_failed_delivery)

        updated_attrs = { "#{interval}_notification_sent_at" => Time.current }
        updated_attrs[:expire_notification_delivered] = true if interval == :seven_days
        tokens_with_delivered_notifications.update_all(updated_attrs)

        notifications_delivered += tokens_with_delivered_notifications.count
      end

      log_extra_metadata_on_done(
        :total_notification_delivered_for_resource_access_tokens, notifications_delivered)
      log_extra_metadata_on_done(
        :total_resource_bot_without_membership, project_bot_ids_without_resource.count)
      log_extra_metadata_on_done(
        :total_failed_notifications_for_resource_bots, project_bot_ids_with_failed_delivery.count)
    end

    def process_bot_user(project_bot, interval)
      return :no_resource if project_bot.resource_bot_resource.nil?

      with_context(user: project_bot) do
        # project bot does not have more than 1 token
        expiring_user_token = project_bot.personal_access_tokens.first

        execute_web_hooks(project_bot, expiring_user_token) if interval == :seven_days

        interval_days = PersonalAccessToken.notification_interval(interval)
        deliver_bot_notifications(project_bot, expiring_user_token.name, days_to_expire: interval_days)
      end

      :success
    rescue StandardError => e
      log_exception(e, project_bot)

      :failed_delivery
    end

    def deliver_bot_notifications(bot_user, token_name, params = {})
      notification_service.bot_resource_access_token_about_to_expire(bot_user, token_name, params)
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

    def execute_web_hooks(bot_user, token)
      resource = bot_user.resource_bot_resource

      return unless resource
      return if resource.is_a?(Project) && !resource.has_active_hooks?(:resource_access_token_hooks)

      hook_data = Gitlab::DataBuilder::ResourceAccessToken.build(token, :expiring, resource)
      resource.execute_hooks(hook_data, :resource_access_token_hooks)
    end

    def notification_service
      NotificationService.new
    end
    strong_memoize_attr :notification_service

    def base_scope(interval)
      PersonalAccessToken
       .scope_for_notification_interval(interval)
       .project_access_token
    end
    # rubocop: enable CodeReuse/ActiveRecord
  end
end
