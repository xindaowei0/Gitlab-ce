# frozen_string_literal: true

module Gitlab
  module Ci
    module Components
      class ExternalPath
        # TODO: we should have this in an application setting
        EXTERNAL_SERVER_ALLOWLIST = %w[http://gdk.test:3000 http://gdk.test:3001 http://gdk.test:9393].freeze
        CACHE_EXPIRY = 10.minutes

        def self.match?(address)
          address.include?('@') && EXTERNAL_SERVER_ALLOWLIST.any? { |server| address.start_with?(server) }
        end

        def initialize(address:)
          full_path, @version = address.to_s.split('@', 2)
          @server = EXTERNAL_SERVER_ALLOWLIST.find { |server| address.start_with?(server) }

          project_with_component_path = full_path.delete_prefix("#{@server}/")
          @project_path = extract_project_path(project_with_component_path)
          @component_path = project_with_component_path.delete_prefix("#{@project_path}/")
        end

        def fetch_content!(*)
          # TODO: We may also implement these steps;
          # 1. Check if the component is already cached in the short-term cache.
          # 2. If not, fetch the component from the external server.
          # 3. If the component is fetched, cache it in the short-term and long-term caches.
          # 4. If the external server is down, check the long-term cache.

          content = Rails.cache.fetch(remote_address, expires_in: CACHE_EXPIRY) do
            fetch_component
          end
          return unless content

          ::Ci::Catalog::ComponentsProject::ComponentData.new(content: content, path: component_path)
        end

        #
        # TODO: are these important for lib/gitlab/ci/config/external/file/component.rb?
        #

        def project
          nil
        end

        def sha
          nil
        end

        def component_name
          component_path
        end

        # TODO: handle this
        def invalid_usage_for_latest?
          false
        end

        private

        attr_reader :server, :project_path, :component_path, :version

        def fetch_component
          response = Gitlab::HTTP.get(remote_address)

          return if !response.success? || response.body.blank?

          Gitlab::Json.parse(response.body).fetch('content', nil)
        rescue *Gitlab::HTTP::HTTP_ERRORS # => e
          # TODO: handle error
          # ap "*** response error message: #{e.message}"
          nil
        end

        def remote_address
          "#{server}/api/v4/projects/#{CGI.escape(project_path)}/components/#{component_path}?version=#{version}"
        end
        # TODO: strong memoize

        # TODO: copied from lib/gitlab/ci/components/instance_path.rb
        # Given a path like "my-org/sub-group/the-project/the-component"
        # we expect that the last `/` is the separator between the project full path and the
        # component name.
        def extract_project_path(path)
          return if path.start_with?('/') # invalid project full path.

          index = path.rindex('/') # find index of last `/` in the path
          return unless index

          path[0..index - 1]
        end
      end
    end
  end
end
