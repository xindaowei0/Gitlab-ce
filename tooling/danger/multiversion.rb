# frozen_string_literal: true

require "graphql"
require "net/http"
require "uri"
require "json"

module Tooling
  module Danger
    module Multiversion
      FRONTEND_REGEX = %r{\A((ee|jh)/)?app/assets/.*(\.(vue|js|graphql))\z}
      GRAPHQL_BACKEND_REGEX = %r{\A((ee|jh)/)?app/graphql/}

      def check!
        return unless helper.ci?
        return if graphql_files.empty?

        graphql_schema = get_current_graphql_schema

        errors = graphql_files.map do |path|
          fields_errors = ::File.read(path)
            .then { |text| ::GraphQL.parse(text) }
            .then { |query| graphql_schema.validate(query) }
            .map { |error| "   - #{error.field_name}: #{error.message}" }

          <<~MARKDOWN
          - #{path} is invalid:
          #{fields_errors.join("\n")}
          MARKDOWN
        end

        markdown format("Errors found on:\n%{errors}", errors: errors)
      end

      private

      def get_current_graphql_schema
        schema_definition = Net::HTTP.post(
          URI("https://gitlab.com/api/graphql"),
          { "query" => "{ __schema { types { name } } }" }.to_json,
          "Content-Type" => "application/json"
        ).body

        GraphQL::Schema.from_definition(schema_definition)
      end

      def graphql_files
        @graphql_files ||= (git.added_files + git.modified_files)
          .select { |path| %r{\A(ee/)?app/assets/.*/.*\.graphql\z}.match?(path) }
      end
    end
  end
end
