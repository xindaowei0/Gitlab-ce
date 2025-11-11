# frozen_string_literal: true

module Search
  # Central registry for search scopes across all search contexts
  # Provides a single source of truth for scope definitions, availability,
  # and validation logic
  class Scopes
    # Scope definitions with metadata (CE scopes only)
    # Format: { scope_key => { label:, sort:, contexts:, search_types: } }
    # EE scopes are defined in ee/lib/ee/search/scopes.rb
    SCOPE_DEFINITIONS = {
      projects: {
        label: -> { _('Projects') },
        sort: 1,
        contexts: [:global, :group],
        search_types: [:basic, :advanced, :zoekt]
      },
      blobs: {
        label: -> { _('Code') },
        sort: 2,
        contexts: [:project, :group, :global],
        search_types: [:basic, :advanced, :zoekt],
        requires_advanced_search_for: [:global, :group],
        requires_zoekt_for: [:global, :group]
      },
      # sort: 3 is reserved for EE scopes (epics)
      issues: {
        label: -> { _('Issues') },
        sort: 4,
        contexts: [:project, :group, :global],
        search_types: [:basic, :advanced, :zoekt]
      },
      merge_requests: {
        label: -> { _('Merge requests') },
        sort: 5,
        contexts: [:project, :group, :global],
        search_types: [:basic, :advanced, :zoekt]
      },
      wiki_blobs: {
        label: -> { _('Wiki') },
        sort: 6,
        contexts: [:project, :group, :global],
        search_types: [:basic, :advanced],
        requires_advanced_search_for: [:global, :group]
      },
      commits: {
        label: -> { _('Commits') },
        sort: 7,
        contexts: [:project, :group, :global],
        search_types: [:basic, :advanced],
        requires_advanced_search_for: [:global, :group]
      },
      notes: {
        label: -> { _('Comments') },
        sort: 8,
        contexts: [:project, :group, :global],
        search_types: [:basic, :advanced],
        requires_advanced_search_for: [:global, :group]
      },
      milestones: {
        label: -> { _('Milestones') },
        sort: 9,
        contexts: [:project, :group, :global],
        search_types: [:basic, :advanced, :zoekt]
      },
      users: {
        label: -> { _('Users') },
        sort: 10,
        contexts: [:project, :group, :global],
        search_types: [:basic, :advanced, :zoekt]
      },
      snippet_titles: {
        label: -> { _('Snippets') },
        sort: 11,
        contexts: [:global, :group],
        search_types: [:basic, :advanced]
      }
    }.freeze

    # Map of scopes to their required application setting for global search (CE scopes)
    # EE scopes are added in ee/lib/ee/search/scopes.rb
    GLOBAL_SEARCH_SETTING_MAP = {
      'issues' => :global_search_issues_enabled?,
      'merge_requests' => :global_search_merge_requests_enabled?,
      'snippet_titles' => :global_search_snippet_titles_enabled?,
      'users' => :global_search_users_enabled?
    }.freeze

    class << self
      # Get all scope names
      def all_scope_names
        scope_definitions.keys.map(&:to_s)
      end

      # Get scopes available for a specific context (global, group, project)
      # @param context [Symbol] :global, :group, or :project
      # @param search_type [Symbol] :basic, :advanced, or :zoekt
      # @param user [User] current user for feature flag checks (optional)
      # @return [Array<String>] Array of scope names available for the context
      def available_for_context(context:, search_type: :basic, _user: nil)
        scope_definitions.select do |_key, definition|
          definition[:contexts].include?(context) &&
            search_type_matches?(definition[:search_types], search_type, context, definition)
        end.keys.map(&:to_s)
      end

      # Check if a scope should be hidden when work_item_scope_frontend is enabled
      # @param scope [Symbol] Scope key to check
      # @param user [User] current user for feature flag checks (optional)
      # @return [Boolean] True if scope should be hidden
      def hidden_by_work_item_scope?(scope, user = nil)
        return false unless user
        return false unless ::Feature.enabled?(:work_item_scope_frontend, user)

        # When work_item_scope_frontend is enabled, issues and epics are hidden
        # as they become sub-items under "Work items"
        [:issues, :epics].include?(scope)
      end

      # Check if a scope is valid for the current instance
      # @param scope [String] Scope name to check
      # @param context [Symbol] :global, :group, or :project (optional)
      # @return [Boolean] True if scope is valid
      def valid_scope?(scope, context: nil)
        return false if scope.blank?

        scope_sym = scope.to_sym
        definition = scope_definitions[scope_sym]
        return false unless definition

        # Check context if provided
        return false if context && definition[:contexts].exclude?(context)

        true
      end

      # Get scopes that are enabled based on global search settings
      # @param context [Symbol] :global, :group, or :project
      # @param settings [ApplicationSetting] Application settings object
      # @return [Array<String>] Array of enabled scope names
      def enabled_scopes(context:, settings: nil)
        settings ||= ::Gitlab::CurrentSettings.current_application_settings

        available_for_context(
          context: context,
          search_type: current_search_type
        ).select do |scope|
          scope_enabled_for_global_search?(scope, settings, context)
        end
      end

      # Check if a scope is enabled for global search based on settings
      # @param scope [String] Scope name
      # @param settings [ApplicationSetting] Application settings object
      # @param context [Symbol] Search context
      # @return [Boolean] True if scope is enabled
      def scope_enabled_for_global_search?(scope, settings, context)
        # Project searches don't check global search settings
        return true if context == :project

        setting_method = global_search_setting_map[scope.to_s]
        return false if setting_method && !settings.public_send(setting_method) # rubocop:disable GitlabSecurity/PublicSend -- setting_method is validated from GLOBAL_SEARCH_SETTING_MAP

        true
      end

      # Get the label for a scope
      # @param scope [String] Scope name
      # @return [String, nil] Human-readable label
      def label_for(scope)
        label = scope_definitions[scope.to_sym]&.dig(:label)
        label.respond_to?(:call) ? label.call : label
      end

      # Get scopes suitable for default scope dropdown in admin UI
      # Returns scopes that:
      # - Are available on this instance (CE vs EE)
      # - Can be used in multiple contexts (not snippet_titles which is special)
      # - Are commonly useful as defaults
      # @return [Array<Hash>] Array of { value:, text: } for dropdown
      def default_scope_options
        options = available_for_context(
          context: :global,
          search_type: current_search_type
        ).map do |scope|
          {
            value: scope,
            text: label_for(scope) || scope.to_s.titleize
          }
        end

        # Sort by the defined sort order
        options.sort_by do |opt|
          scope_definitions[opt[:value].to_sym]&.dig(:sort) || 999
        end
      end

      # Validate that a default scope is compatible with current settings
      # @param scope [String] Scope to validate
      # @param settings [ApplicationSetting] Application settings
      # @return [Array<String>] Array of error messages (empty if valid)
      def validate_default_scope(scope, settings)
        errors = []

        return errors if scope.blank?

        unless valid_scope?(scope, context: :global)
          errors << "#{scope} is not a valid search scope for this instance"
          return errors
        end

        # Check if scope is disabled by global search settings
        setting_method = global_search_setting_map[scope]
        # rubocop:disable GitlabSecurity/PublicSend -- setting_method is validated from GLOBAL_SEARCH_SETTING_MAP
        if setting_method && !settings.public_send(setting_method)
          # rubocop:enable GitlabSecurity/PublicSend
          setting_name = setting_method.to_s.delete('?').humanize
          errors << "#{label_for(scope)} scope is currently disabled. " \
            "Enable '#{setting_name}' before setting it as the default."
        end

        errors
      end

      # Get the default scope for a given context with automatic fallback
      # Respects the configured global_search_default_scope setting
      # Falls back to an available scope if the configured default is not available
      # @param context [Symbol] :global, :group, or :project
      # @param search_type [Symbol] :basic, :advanced, or :zoekt
      # @param user [User] Current user for feature flag checks (optional)
      # @param settings [ApplicationSetting] Application settings (optional)
      # @return [String] Default scope name
      def default_scope(context:, search_type: :basic, user: nil, settings: nil)
        settings ||= ::Gitlab::CurrentSettings.current_application_settings
        configured_default = settings.global_search_default_scope

        # Get available scopes for this context
        available_scopes = available_for_context(
          context: context,
          search_type: search_type,
          _user: user
        )

        # Filter out scopes that are disabled by global search settings
        enabled_scopes = available_scopes.select do |scope|
          scope_enabled_for_global_search?(scope, settings, context)
        end

        # Filter out scopes hidden by work item feature flag
        visible_scopes = enabled_scopes.reject do |scope|
          hidden_by_work_item_scope?(scope.to_sym, user)
        end

        # If configured default is available and enabled, use it
        return configured_default if configured_default.present? && visible_scopes.include?(configured_default)

        # Fallback logic: use first available scope based on sort order
        fallback_scope = visible_scopes.min_by do |scope|
          scope_definitions[scope.to_sym]&.dig(:sort) || 999
        end

        fallback_scope || 'projects' # Ultimate fallback
      end

      # Returns the scope definitions (can be overridden in EE)
      def scope_definitions
        SCOPE_DEFINITIONS
      end

      # Returns the current search type (can be overridden in EE)
      def current_search_type
        # CE only has basic search
        :basic
      end

      private

      # Returns the global search setting map (can be overridden in EE)
      def global_search_setting_map
        GLOBAL_SEARCH_SETTING_MAP
      end

      def search_type_matches?(allowed_types, search_type, context, definition)
        return false unless allowed_types.include?(search_type)

        # Check if this scope requires advanced search or zoekt for the given context
        if search_type == :basic
          requires_advanced = definition[:requires_advanced_search_for]
          requires_zoekt = definition[:requires_zoekt_for]

          return false if requires_advanced&.include?(context)
          return false if requires_zoekt&.include?(context)
        end

        true
      end
    end
  end
end

Search::Scopes.prepend_mod
