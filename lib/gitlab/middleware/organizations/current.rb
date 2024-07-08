# frozen_string_literal: true

module Gitlab
  module Middleware
    module Organizations
      # Logic of setting the Current.organization:
      #   - Request header value from injection on frontend
      #   - TODO: Request header from injection from routing layer
      #     see ideas in https://gitlab.com/gitlab-org/gitlab/-/merge_requests/144811#note_1784126192
      class Current
        def initialize(app)
          @app = app
        end

        def call(env)
          @request = Rack::Request.new(env)

          ::Current.organization = calculated_organization

          @app.call(env)
        end

        private

        POSITIVE_INTEGER_REGEX = %r{\A[1-9]\d*\z}

        def calculated_organization
          find_from_path
        end

        def find_from_path(path = nil)
          path ||= @request.path.split('/').compact_blank
          return if path.empty?

          routable = Routable.find_by_full_path(path.join('/'))
          return routable.organization if routable

          find_from_path(path[0...-1])
        end
      end
    end
  end
end
