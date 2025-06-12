# frozen_string_literal: true

# YAML-Enhanced Policy Base Class
# This demonstrates how policies could be simplified using YAML permission definitions

# rubocop:disable Gitlab/BoundedContexts -- Experimental YAML permission system
module YamlPermissionLoader
  extend ActiveSupport::Concern

  class_methods do
    def load_permissions_from_yaml(permissions_dir:)
      @yaml_permissions = {}

      Dir.glob(Rails.root.join(permissions_dir, '*.yml')).each do |file|
        permission_data = YAML.load_file(file)
        permission_name = permission_data['permission']['name']
        @yaml_permissions[permission_name.to_sym] = permission_data['permission']
      end
    end

    def yaml_permissions
      @yaml_permissions ||= {}
    end

    def define_yaml_permission_rules
      yaml_permissions.each_key do |permission_name|
        # Define a single runtime rule for each YAML-defined permission
        rule { yaml_permission_allowed?(permission_name) }.enable permission_name
      end
    end
  end

  # Runtime permission checking - evaluates all YAML conditions for specific user/resource
  def yaml_permission_allowed?(permission_name)
    permission_data = self.class.yaml_permissions[permission_name]
    return false unless permission_data

    # 1. License check (fastest - short circuit early)
    return false unless license_allows?(permission_data['licenses'])

    # 2. Feature flag check
    return false unless feature_flags_allow?(permission_data['feature_flags'])

    # 3. Settings dependencies check
    return false unless settings_allow?(permission_data['settings_dependencies'])

    # 4. External authorization check
    return false unless external_auth_allows?(permission_data['external_authorization'])

    # 5. Prevented by conditions check
    return false if prevented_by_conditions_met?(permission_data['prevented_by'])

    # 6. Granted by conditions check (must have at least one granted_by condition met)
    granted_by_conditions_met?(permission_data['granted_by'])
  end

  private

  def license_allows?(license_config)
    return true unless license_config # No license requirements

    return true if license_config['free'] && !Gitlab.ee?
    return true if license_config['premium'] && License.current&.premium?
    return true if license_config['ultimate'] && License.current&.ultimate?

    false
  end

  def feature_flags_allow?(feature_flags)
    return true unless feature_flags&.any?

    feature_flags.all? do |flag_name|
      # NOTE: Dynamic feature flag checking - consider using literal symbols in YAML
      # rubocop:disable Gitlab/FeatureFlagKeyDynamic -- YAML-defined flags need dynamic checking
      Feature.enabled?(flag_name.to_sym, subject)
      # rubocop:enable Gitlab/FeatureFlagKeyDynamic
    end
  end

  def settings_allow?(settings_deps)
    return true unless settings_deps

    # Check project settings
    project_settings = settings_deps['project'] || []
    return false unless project_settings_allow?(project_settings)

    # Check namespace settings
    namespace_settings = settings_deps['namespace'] || []
    return false unless namespace_settings_allow?(namespace_settings)

    true
  end

  def project_settings_allow?(project_settings)
    project_settings.all? do |setting_rule|
      setting_name = setting_rule['setting']
      required_values = setting_rule['required_value']
      prevents_when = setting_rule['prevents_when']

      current_value = project_setting_value(setting_name)

      if prevents_when
        current_value != prevents_when
      elsif required_values
        Array(required_values).include?(current_value)
      else
        true
      end
    end
  end

  def namespace_settings_allow?(namespace_settings)
    namespace_settings.all? do |setting_rule|
      setting_name = setting_rule['setting']
      required_value = setting_rule['required_value']
      prevents_when = setting_rule['prevents_when']
      applies_when = setting_rule['applies_when']

      # Skip if applies_when condition is not met
      next true if applies_when && !eval_condition(applies_when)

      current_value = namespace_setting_value(setting_name)

      if prevents_when
        current_value != prevents_when
      elsif required_value
        current_value == required_value
      else
        true
      end
    end
  end

  def external_auth_allows?(external_auth_config)
    return true unless external_auth_config&.dig('subject_to_external_auth')

    # Use existing external authorization logic
    classification_label_authorized?
  end

  def prevented_by_conditions_met?(prevented_by)
    return false unless prevented_by&.any?

    prevented_by.any? do |prevent_rule|
      condition = prevent_rule['condition']
      combined_with = prevent_rule['combined_with']

      if combined_with
        eval_condition(condition) && eval_condition(combined_with)
      else
        eval_condition(condition)
      end
    end
  end

  def granted_by_conditions_met?(granted_by)
    return false unless granted_by&.any?

    granted_by.any? do |grant_rule|
      condition = grant_rule['condition']
      combined_with = grant_rule['combined_with']

      if combined_with
        eval_condition(condition) && eval_condition(combined_with)
      else
        eval_condition(condition)
      end
    end
  end

  def eval_condition(condition_str)
    # Handle negation
    if condition_str.start_with?('~')
      !eval_positive_condition(condition_str[1..])
    else
      eval_positive_condition(condition_str)
    end
  end

  def eval_positive_condition(condition_str)
    condition_mapping = {
      'guest_access' => -> { can?(:guest_access) },
      'reporter_access' => -> { can?(:reporter_access) },
      'developer_access' => -> { can?(:developer_access) },
      'maintainer_access' => -> { can?(:maintainer_access) },
      'owner_access' => -> { can?(:owner_access) },
      'public_access' => -> { can?(:public_access) },
      'issues_disabled' => -> { issues_disabled? },
      'archived' => -> { archived? },
      'classification_label_authorized' => -> { classification_label_authorized? },
      'read_cross_project' => -> { can?(:read_cross_project) },
      'issues_visible_to_user' => -> { issues_visible_to_user? },
      'read_project_for_iids' => -> { can?(:read_project_for_iids) }
    }

    condition_proc = condition_mapping[condition_str]
    return condition_proc.call if condition_proc

    # For unknown conditions, use safe method checking
    safe_call_method(condition_str)
  end

  def safe_call_method(method_name)
    method_sym = method_name.to_sym
    return false unless respond_to?(method_sym, true)

    # rubocop:disable GitlabSecurity/PublicSend -- Safe method checking with validation
    public_send(method_sym)
    # rubocop:enable GitlabSecurity/PublicSend
  rescue StandardError
    false
  end

  def project_setting_value(setting_name)
    case setting_name
    when 'issues_access_level'
      project.project_feature&.issues_access_level
    when 'visibility_level'
      project.visibility_level
    else
      safe_project_method_call(setting_name)
    end
  end

  def safe_project_method_call(method_name)
    method_sym = method_name.to_sym
    return unless project.respond_to?(method_sym)

    # rubocop:disable GitlabSecurity/PublicSend -- Safe method checking with validation
    project.public_send(method_sym)
    # rubocop:enable GitlabSecurity/PublicSend
  rescue StandardError
    nil
  end

  def namespace_setting_value(setting_name)
    case setting_name
    when 'issues_enabled'
      project.namespace&.namespace_settings&.issues_enabled
    when 'external_users_can_read_issues'
      project.namespace&.namespace_settings&.external_users_can_read_issues
    else
      safe_namespace_method_call(setting_name)
    end
  end

  def safe_namespace_method_call(method_name)
    return unless project.namespace.respond_to?(method_name.to_sym)

    # rubocop:disable GitlabSecurity/PublicSend -- Safe method checking with validation
    project.namespace.public_send(method_name.to_sym)
    # rubocop:enable GitlabSecurity/PublicSend
  rescue StandardError
    nil
  end

  def issues_disabled?
    !access_allowed_to?(:issues)
  end

  def issues_visible_to_user?
    subject.feature_available?(:issues, user)
  end

  def subject
    @subject
  end

  def user
    @user
  end
end
# rubocop:enable Gitlab/BoundedContexts

class YamlPolicy < BasePolicy
  include YamlPermissionLoader

  # Load all permission definitions from YAML
  load_permissions_from_yaml(permissions_dir: 'config/permissions')

  # Traditional conditions remain the same
  desc "User has guest access"
  condition(:guest) { team_member? }

  desc "User has reporter access"
  condition(:reporter) { team_access_level >= Gitlab::Access::REPORTER }

  desc "User has developer access"
  condition(:developer) { team_access_level >= Gitlab::Access::DEVELOPER }

  desc "User has maintainer access"
  condition(:maintainer) { team_access_level >= Gitlab::Access::MAINTAINER }

  desc "User has owner access"
  condition(:owner) { team_access_level >= Gitlab::Access::OWNER }

  desc "Project is public"
  condition(:public_project, scope: :subject) { project.public? }

  desc "Issues feature is disabled"
  condition(:issues_disabled, scope: :subject) { !access_allowed_to?(:issues) }

  desc "Project is archived"
  condition(:archived, scope: :subject) { project.archived? }

  desc "Classification label authorized"
  condition(:classification_label_authorized, score: 32) do
    ::Gitlab::ExternalAuthorization.access_allowed?(
      @user,
      @subject.external_authorization_classification_label,
      @subject.full_path
    )
  end

  # Define YAML-based permission rules (at class load time)
  define_yaml_permission_rules

  # Manual rules for complex business logic that doesn't fit YAML patterns
  rule { guest }.enable :guest_access
  rule { reporter }.enable :reporter_access
  rule { developer }.enable :developer_access
  rule { maintainer }.enable :maintainer_access
  rule { owner }.enable :owner_access

  rule { public_project }.enable :public_access

  # Complex conditional logic that's hard to express in YAML
  rule { can?(:maintainer_access) }.policy do
    enable :admin_project
    enable :invite_member
    enable :admin_integrations
  end

  private

  def team_member?
    return false if @user.nil?
    return false unless user_is_user?

    team_access_level >= Gitlab::Access::GUEST
  end

  def team_access_level
    return -1 if @user.nil?
    return -1 unless user_is_user?

    @team_access_level ||= project.team.max_member_access(@user.id)
  end

  def access_allowed_to?(feature)
    return false unless project.project_feature

    case project.project_feature.access_level(feature)
    when ProjectFeature::DISABLED
      false
    when ProjectFeature::PRIVATE
      can?(:read_all_resources) || team_access_level >= ProjectFeature.required_minimum_access_level(feature)
    else
      true
    end
  end

  def project
    @subject
  end
end
