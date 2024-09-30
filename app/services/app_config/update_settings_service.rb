# frozen_string_literal: true

module AppConfig
  class UpdateSettingsService
    include ValidatesClassificationLabel

    # rubocop:disable Naming/InclusiveLanguage -- requires attribute renaming
    MARKDOWN_CACHE_INVALIDATING_PARAMS = %w[
      asset_proxy_enabled
      asset_proxy_url
      asset_proxy_secret_key
      asset_proxy_whitelist
    ].freeze
    # rubocop:enable Naming/InclusiveLanguage

    def initialize(current_user:, params:)
      @current_user = current_user
      @params = params
      @application_setting = ApplicationSetting.find_or_create_without_cache
    end

    def execute
      unless Ability.allowed?(current_user, :update_application_setting, application_setting)
        return ServiceResponse.error(
          message: 'Insufficient permissions to update settings',
          reason: :forbidden,
          payload: { settings: application_setting })
      end

      unsafe_execute!
    end

    def unsafe_execute!
      if update_settings
        auto_approve_blocked_users

        ServiceResponse.success(
          message: 'Application settings updated successfully',
          payload: { settings: application_setting })
      else
        ServiceResponse.error(
          message: 'Application settings update failed',
          reason: :validation_failed,
          payload: { settings: application_setting })
      end
    end

    private

    attr_reader :current_user, :params, :application_setting

    def update_settings
      unless bypass_external_auth?
        validate_classification_label(application_setting, :external_authorization_service_default_label)
      end

      return false if application_setting.errors.any?

      params[:enabled_git_access_protocol] = '' if params[:enabled_git_access_protocol] == 'all'

      # TODO: each of these strategies should be separate modifier classes that can be stacked together
      update_terms(@params.delete(:terms))
      update_default_branch_protection_defaults(@params[:default_branch_protection_defaults])
      update_legacy_default_branch_protection_defaults(@params[:default_branch_protection])
      # rubocop:disable Naming/InclusiveLanguage -- requires attribute renaming
      add_to_outbound_local_requests_whitelist(@params.delete(:add_to_outbound_local_requests_whitelist))
      # rubocop:enable Naming/InclusiveLanguage

      if params.key?(:performance_bar_allowed_group_path)
        group_id = process_performance_bar_allowed_group_id

        return false if application_setting.errors.any?

        params[:performance_bar_allowed_group_id] = group_id
      end

      if usage_stats_updated? && !params.delete(:skip_usage_stats_user)
        params[:usage_stats_set_by_user_id] = current_user.id
      end

      @application_setting.assign_attributes(params)

      if invalidate_markdown_cache?
        @application_setting[:local_markdown_version] = @application_setting.local_markdown_version + 1
      end

      @application_setting.save
    end

    def usage_stats_updated?
      params.key?(:usage_ping_enabled) || params.key?(:version_check_enabled)
    end

    # rubocop:disable Naming/InclusiveLanguage -- requires attribute renaming
    def add_to_outbound_local_requests_whitelist(values)
      values_array = Array(values).reject(&:empty?)
      return if values_array.empty?

      @application_setting.add_to_outbound_local_requests_whitelist(values_array)
    end
    # rubocop:enable Naming/InclusiveLanguage

    def invalidate_markdown_cache?
      !params.key?(:local_markdown_version) &&
        (@application_setting.changes.keys & MARKDOWN_CACHE_INVALIDATING_PARAMS).any?
    end

    def update_terms(terms)
      return unless terms.present?

      # Avoid creating a new terms record if the text is exactly the same.
      terms = terms.strip
      return if terms == @application_setting.terms

      ApplicationSetting::Term.create(terms: terms)
      @application_setting.reset_memoized_terms
    end

    def update_legacy_default_branch_protection_defaults(default_branch_protection)
      return unless default_branch_protection.present?

      # We are migrating default_branch_protection from an integer
      # column to a jsonb column. While completing the rest of the
      # work, we want to start translating the updates sent to the
      # existing column into the json. Eventually, we will be updating
      # the jsonb column directly and deprecating the original update
      # path. Until then, we want to sync up both columns.
      protection = Gitlab::Access::BranchProtection.new(default_branch_protection.to_i)
      @application_setting.default_branch_protection_defaults = protection.to_hash
    end

    def update_default_branch_protection_defaults(default_branch_protection_defaults)
      return unless default_branch_protection_defaults.present?

      @application_setting.default_branch_protection_defaults.merge!(default_branch_protection_defaults)
    end

    def process_performance_bar_allowed_group_id
      group_full_path = params.delete(:performance_bar_allowed_group_path)
      enable_param_on = Gitlab::Utils.to_boolean(params.delete(:performance_bar_enabled))
      performance_bar_enabled = enable_param_on.nil? || enable_param_on # Default to true

      return if group_full_path.blank?
      return if enable_param_on == false # Explicitly disabling

      unless performance_bar_enabled
        application_setting.errors.add(
          :performance_bar_allowed_group_id, 'not allowed when performance bar is disabled')
        return
      end

      group = Group.find_by_full_path(group_full_path.chomp('/'))

      unless group
        application_setting.errors.add(:performance_bar_allowed_group_id, 'not found')
        return
      end

      group.id
    end

    def bypass_external_auth?
      params.key?(:external_authorization_service_enabled) &&
        !Gitlab::Utils.to_boolean(params[:external_authorization_service_enabled])
    end

    def auto_approve_blocked_users
      return unless should_auto_approve_blocked_users?

      ApproveBlockedPendingApprovalUsersWorker.perform_async(current_user.id)
    end

    def should_auto_approve_blocked_users?
      return false unless application_setting.previous_changes.key?(:require_admin_approval_after_user_signup)

      enabled_previous, enabled_current = application_setting
        .previous_changes[:require_admin_approval_after_user_signup]

      enabled_previous && !enabled_current
    end
  end
end

AppConfig::UpdateSettingsService.prepend_mod
