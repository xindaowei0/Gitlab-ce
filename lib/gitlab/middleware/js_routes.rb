# frozen_string_literal: true

module Gitlab
  module Middleware
    class JsRoutes < ::JsRoutes::Middleware
      DIGEST_FILE_PATH = Rails.root.join('tmp/js_routes_hash')

      def initialize(app)
        super
        @digest = read_digest
      end

      def call(env)
        @current_env = env

        response = super

        write_digest(@digest)

        response
      end

      def regenerate
        return if skip_regeneration?

        Gitlab::JsRoutes.generate!
      end

      protected

      def fetch_digest
        route_specs = Rails.application.routes.routes.map do |route|
          "#{route.verb} #{route.path.spec}"
        end.sort.join("\n")

        Digest::SHA256.hexdigest(route_specs)
      end

      private

      def read_digest
        return unless File.exist?(DIGEST_FILE_PATH)

        File.read(DIGEST_FILE_PATH).strip
      end

      def write_digest(digest)
        File.write(DIGEST_FILE_PATH, digest)
      end

      def skip_regeneration?
        return false unless @current_env

        # Only regenerate for GET requests to HTML pages
        method = @current_env['REQUEST_METHOD']
        accept = @current_env['HTTP_ACCEPT'].to_s

        method != 'GET' || accept.exclude?('text/html')
      end
    end
  end
end
