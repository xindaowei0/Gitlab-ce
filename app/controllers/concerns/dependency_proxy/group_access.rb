# frozen_string_literal: true

module DependencyProxy
  module GroupAccess
    extend ActiveSupport::Concern

    included do
      before_action :verify_dependency_proxy_available!
      before_action :authorize_read_dependency_proxy!
    end

    private

    def auth_token
      @auth_token
    end

    def verify_dependency_proxy_available!
      render_404 unless group&.dependency_proxy_feature_available?
    end

    def authorize_read_dependency_proxy!
      auth_user_or_token =
        if auth_token && auth_user.is_a?(User) && (auth_user.project_bot? || auth_user.human?)
          auth_token
        else
          auth_user
        end

      return if can?(auth_user_or_token, :read_dependency_proxy, group&.dependency_proxy_for_containers_policy_subject)

      access_denied!
    end
  end
end

DependencyProxy::GroupAccess.prepend_mod_with('DependencyProxy::GroupAccess')
