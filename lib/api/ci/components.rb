# frozen_string_literal: true

module API
  module Ci
    class Components < ::API::Base
      feature_category :pipeline_composition
      urgency :low

      # The Cells routing service will redirect the request to the correct Cell according to
      # the namespace/project in the URL. https://docs.gitlab.com/ee/architecture/blueprints/cells/http_routing_service.html
      params do
        requires :id, type: String, desc: 'The URL-encoded path of the project'
      end
      resource :projects, requirements: ::API::API::NAMESPACE_OR_PROJECT_REQUIREMENTS do
        desc 'Get a specific component' do
          success Entities::Ci::Component
          failure [
            { code: 404, message: 'Not found' }
          ]
        end
        params do
          requires :path, type: String, desc: 'The path of the component'
          requires :version, type: String, desc: 'The version of the component'
        end
        get ':id/components/:path' do
          cache_action(params, expires_in: ::Gitlab::Ci::Components::ExternalPath::CACHE_EXPIRY) do
            component_path = "#{params[:id]}/#{params[:path]}@#{params[:version]}"
            result = ::Gitlab::Ci::Components::InstancePath.new(
              address: "#{Gitlab.config.gitlab_ci.server_fqdn}/#{component_path}"
            ).fetch_content!(current_user: nil)

            if result&.content.nil?
              not_found!
            else
              present result, with: Entities::Ci::Component
            end
          end
        end
      end
    end
  end
end
