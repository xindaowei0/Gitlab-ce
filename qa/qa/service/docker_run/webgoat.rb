# frozen_string_literal: true

module QA
  module Service
    module DockerRun
      class Webgoat < Base
        DEFAULT_SERVER_PORT = 8080
        DEFAULT_ADMIN_PORT = 9090

        def initialize
          super
          @image = 'registry.gitlab.com/gitlab-org/security-products/dast/webgoat-8.0@sha256:' \
                   'bc09fe2e0721dfaeee79364115aeedf2174cce0947b9ae5fe7c33312ee019a4e'
          @name = 'webgoatserver'
        end

        def ip_address
          ip_address = `docker inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' #{name}`.strip
          return host_name if ip_address.empty?
          ip_address
        end

        private

        def server_env_var
          "WEBGOAT_PORT"
        end

        def admin_env_var
          "WEBGOAT_SSRF_PORT"
        end
      end
    end
  end
end
