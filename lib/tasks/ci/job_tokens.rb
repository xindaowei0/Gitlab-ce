# frozen_string_literal: true

require 'gitlab/json'

module Tasks
  module Ci
    module JobTokens
      class CheckPoliciesTask
        def initialize
          @routes = API::API.routes
        end

        def run
          check_route_coverage!
          validate_routes!
        end

        private

        def check_route_coverage!
          allowed_routes_without_policies = find_allowed_routes_without_policies
          if allowed_routes_without_policies.empty?
            puts 'All allowed routes for CI/CD Job Tokens have policies defined.'
          else
            heading = '#' * 10
            puts heading
            puts '#'
            puts "# The following routes are allowed for CI/CD Job Tokens but have no policies defined:"
            puts '#'
            puts "| Method | Path | Description |"
            puts "| ------ | ---- | ----------- |"
            allowed_routes_without_policies.each { |row| puts row }
            puts '#'
            puts heading

            abort
          end
        end

        def find_allowed_routes_without_policies
          @routes
            .find_all { |route| select_allowed_routes_without_policies(route) }
            .map { |route| format(route) }
            .sort
        end

        def select_allowed_routes_without_policies(route)
          return unless route.version == 'v4'

          route.settings.dig(:authentication, :job_token_allowed) && policies_for(route).empty?
        end

        def validate_routes!
          invalid_policies = find_job_token_policies - valid_job_token_policies
          if invalid_policies.empty?
            puts 'All defined CI/CD Job Token policies are valid.'
          else
            heading = '#' * 10
            puts heading
            puts '#'
            puts "# The following routes have invalid CI/CD Job Token policies:"
            puts '#'
            puts "| Policies | Method | Path | Description |"
            puts "| -------- | ------ | ---- | ----------- |"
            routes_with_invalid_policies(invalid_policies).each { |row| puts row }
            puts '#'
            puts heading

            abort
          end
        end

        def find_job_token_policies
          @routes.filter_map { |route| policies_for(route) }.flatten.uniq
        end

        def valid_job_token_policies
          schema = 'app/validators/json_schemas/ci_job_token_policies.json'
          ::Gitlab::Json.parse(File.read(schema)).dig('items', 'enum').map(&:to_sym)
        end

        def routes_with_invalid_policies(invalid_policies)
          @routes
            .find_all { |route| (policies_for(route) & invalid_policies).present? }
            .map { |route| format(route, include_policies: true) }
            .sort
        end

        def format(route, include_policies: false)
          delimiter = '|'
          row = []
          row << policies_for(route).join(', ') if include_policies
          row << [
            route.options[:method],
            route.path,
            description_for(route)
          ]
          row = row.join(" #{delimiter} ")

          "#{delimiter} #{row} #{delimiter}"
        end

        def policies_for(route)
          Array(route.settings.dig(:authorization, :job_token_policies))
        end
      end
    end
  end
end
