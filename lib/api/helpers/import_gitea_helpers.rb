# frozen_string_literal: true

module API
  module Helpers
    module ImportGiteaHelpers
      def client
        @client ||= Gitlab::LegacyGithubImport::Client.new(params[:personal_access_token], **client_options)
      end

      def access_params
        {
          github_access_token: params[:personal_access_token]
        }
      end

      def provider
        :gitea
      end

      def provider_name
        :gitea
      end

      def provider_url
        params[:gitea_host_url]
      end

      def client_options
        verified_url, provider_hostname = verify_blocked_uri

        {
          host: verified_url.scheme == 'https' ? provider_url : verified_url.to_s,
          api_version: 'v1',
          hostname: provider_hostname
        }
      end

      def verify_blocked_uri
        @verify_blocked_uri ||= Gitlab::UrlBlocker.validate!(
          provider_url,
          allow_localhost: allow_local_requests?,
          allow_local_network: allow_local_requests?,
          schemes: %w[http https]
        )
      rescue Gitlab::HTTP_V2::UrlBlocker::BlockedUrlError => e
        error!(format(s_('Specified URL cannot be used: "%{reason}"'), reason: e.message), 403)
      end

      def allow_local_requests?
        Gitlab::CurrentSettings.allow_local_requests_from_web_hooks_and_services?
      end

      def provider_unauthorized
        error!("Access denied to your #{Gitlab::ImportSources.title(provider.to_s)} account.", 401)
      end

      def too_many_requests
        error!('Too Many Requests', 429)
      end
    end
  end
end
