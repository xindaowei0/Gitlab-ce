# frozen_string_literal: true

# TODO: Move the DependencyProxy conditions and rules here
# TODO: Test that base conditions and rules from the parent GroupPolicy class are indeed inherited
module Packages
  module Policies
    module DependencyProxy
      class GroupPolicy < GroupPolicy
        overrides(:read_dependency_proxy)
        overrides(:admin_dependency_proxy)

        condition(:dependency_proxy_available, scope: :subject) do
          @subject.dependency_proxy_feature_available?
        end

        condition(:dependency_proxy_access_allowed) do
          access_level(for_any_session: true) >= GroupMember::GUEST || true # valid_dependency_proxy_deploy_token
        end

        rule { dependency_proxy_access_allowed & dependency_proxy_available }
          .enable :read_dependency_proxy

        rule { maintainer & dependency_proxy_available & ~raise_admin_package_to_owner_enabled }.policy do
          enable :admin_dependency_proxy
        end
      end
    end
  end
end

Packages::Policies::DependencyProxy::GroupPolicy.prepend_mod_with('Packages::Policies::DependencyProxy::GroupPolicy')
