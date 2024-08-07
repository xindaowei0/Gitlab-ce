# frozen_string_literal: true

module API
  module VirtualRegistries
    module Packages
      class Maven < ::API::Base
        include ::API::Helpers::Authentication

        feature_category :virtual_registry
        urgency :low

        authenticate_with do |accept|
          accept.token_types(:personal_access_token).sent_through(:http_private_token_header)
          accept.token_types(:deploy_token).sent_through(:http_deploy_token_header)
          accept.token_types(:job_token).sent_through(:http_job_token_header)

          accept.token_types(
            :personal_access_token_with_username,
            :deploy_token_with_username,
            :job_token_with_username
          ).sent_through(:http_basic_auth)
        end

        helpers do
          include ::Gitlab::Utils::StrongMemoize

          delegate :group, :upstream, :registry_upstream, to: :registry

          def require_dependency_proxy_enabled!
            not_found! unless ::Gitlab.config.dependency_proxy.enabled
          end

          def registry
            ::VirtualRegistries::Packages::Maven::Registry.find(params[:id])
          end
          strong_memoize_attr :registry
        end

        after_validation do
          not_found! unless Feature.enabled?(:virtual_registry_maven, current_user)

          require_dependency_proxy_enabled!

          authenticate!
        end

        namespace 'virtual_registries/packages/maven' do
          namespace :registries do
            route_param :id, type: Integer, desc: 'The ID of the maven virtual registry' do
              namespace :upstreams do
                include ::API::Concerns::VirtualRegistries::Packages::Maven::UpstreamEndpoints
              end
            end
          end
        end
      end
    end
  end
end
