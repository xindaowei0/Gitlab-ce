# frozen_string_literal: true

module API
  module Concerns
    module VirtualRegistries
      module Packages
        module Endpoint
          extend ActiveSupport::Concern

          NO_BROWSER_EXECUTION_RESPONSE_HEADERS = { 'Content-Security-Policy' => "default-src 'none'" }.freeze
          MAJOR_BROWSERS = %i[webkit firefox ie edge opera chrome].freeze
          WEB_BROWSER_ERROR_MESSAGE = 'This endpoint is not meant to be accessed by a web browser.'

          TIMEOUTS = {
            open: 10,
            read: 10
          }.freeze

          RESPONSE_STATUSES = {
            error: :bad_gateway,
            timeout: :gateway_timeout
          }.freeze

          included do
            include ::API::Helpers::Authentication

            feature_category :virtual_registry
            urgency :low

            helpers do
              def require_non_web_browser!
                browser = ::Browser.new(request.user_agent)
                bad_request!(WEB_BROWSER_ERROR_MESSAGE) if MAJOR_BROWSERS.any? { |b| browser.public_send(:"#{b}?") } # rubocop:disable GitlabSecurity/PublicSend -- Hardcoded list of methods.
              end

              def require_dependency_proxy_enabled!
                not_found! unless ::Gitlab.config.dependency_proxy.enabled
              end

              def send_successful_response_from!(service_response:)
                action, action_params = service_response.to_h.values_at(:action, :action_params)
                case action
                when :workhorse_send_url
                  workhorse_send_url!(url: action_params[:url], headers: action_params[:headers])
                else
                  bad_request!('Unkown workhorse action')
                end
              end

              def send_error_response_from!(reason:)
                case reason
                when :unauthorized
                  unauthorized!
                when :file_not_found_on_upstreams
                  not_found!(result.message)
                else
                  bad_request!(result.message)
                end
              end

              def workhorse_send_url!(url:, headers: {})
                send_workhorse_headers!(
                  Gitlab::Workhorse.send_url(
                    url,
                    headers: headers,
                    allow_redirects: true,
                    timeouts: TIMEOUTS,
                    response_statuses: RESPONSE_STATUSES,
                    response_headers: NO_BROWSER_EXECUTION_RESPONSE_HEADERS
                  )
                )
              end

              def send_workhorse_headers!(headers)
                header(*headers)
                env['api.format'] = :binary
                content_type 'application/octet-stream'
                ok!
              end

              def ok!
                render_api_error!('', 200)
              end
            end

            after_validation do
              unless Feature.enabled?(:virtual_registry_maven, current_user)
                not_found!('Maven virtual registry feature not enabled')
              end

              require_non_web_browser!
              require_dependency_proxy_enabled!

              unauthorized! unless current_user
            end
          end
        end
      end
    end
  end
end
