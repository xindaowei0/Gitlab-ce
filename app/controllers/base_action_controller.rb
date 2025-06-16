# frozen_string_literal: true

# GitLab lightweight base action controller
#
# This class should be limited to content that
# is desired/required for *all* controllers in
# GitLab.
#
# Most controllers inherit from `ApplicationController`.
# Some controllers don't want or need all of that
# logic and instead inherit from `ActionController::Base`.
# This makes it difficult to set security headers and
# handle other critical logic across *all* controllers.
#
# Between this controller and `ApplicationController`
# no controller should ever inherit directly from
# `ActionController::Base`
#
# rubocop:disable Rails/ApplicationController -- This class is specifically meant as a base class for controllers that
# don't inherit from ApplicationController
# rubocop:disable Gitlab/NamespacedClass -- Base controllers live in the global namespace
class BaseActionController < ActionController::Base
  extend ContentSecurityPolicyPatch

  ORGANIZATION_SESSION_KEY = :organization_id

  content_security_policy do |p|
    next if p.directives.blank?
    next unless Gitlab::CurrentSettings.snowplow_enabled? && !Gitlab::CurrentSettings.snowplow_collector_hostname.blank?

    default_connect_src = p.directives['connect-src'] || p.directives['default-src']
    connect_src_values = Array.wrap(default_connect_src) | [Gitlab::CurrentSettings.snowplow_collector_hostname]
    p.connect_src(*connect_src_values)
  end

  protected

  def ensure_current_organization
    return if ::Current.organization_assigned

    ::Current.organization = organization_from_session || determine_current_organization
  end

  def set_current_organization
    organization = determine_current_organization

    ::Current.reset
    ::Current.organization = organization
    session[ORGANIZATION_SESSION_KEY] = organization.id
  end

  def organization_from_session
    return unless session[ORGANIZATION_SESSION_KEY]

    ::Organizations::Organization.find(session[ORGANIZATION_SESSION_KEY])
  end

  def determine_current_organization
    Gitlab::Current::Organization.new(
      params: params.permit(:controller, :namespace_id, :group_id, :id, :organization_path),
      user: current_user
    ).organization
  end
end
# rubocop:enable Gitlab/NamespacedClass
# rubocop:enable Rails/ApplicationController
