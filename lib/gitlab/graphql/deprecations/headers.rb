# frozen_string_literal: true

module Gitlab
  module Graphql
    module Deprecations
      class Headers
        HEADER_FORMAT = '299 GitLab-GraphQL %{type}-%{schema_type}: [%{items}]'

        class << self
          def set(response)
            new(response).set_headers
          end
        end

        def initialize(response)
          @response = response
          @headers = []

          @deprecated_arguments, @deprecated_fields, @experimental_arguments, @experimental_fields =
            Gitlab::Graphql::QueryAnalyzers::SchemaUsageAnalyzer.result.values_at(
              :used_deprecated_arguments,
              :used_deprecated_fields,
              :used_experimental_arguments,
              :used_experimental_fields
            )
        end

        def set_headers
          collect_headers(deprecated_fields, 'Deprecated', 'Fields')
          collect_headers(experimental_fields, 'Experimental', 'Fields')
          collect_headers(deprecated_arguments, 'Deprecated', 'Arguments')
          collect_headers(experimental_arguments, 'Experimental', 'Arguments')

          return unless headers.present?

          all_warnings = Array(response.headers['Warning'])
          all_warnings.concat(headers)

          response.set_header('Warning', all_warnings)

          response
        end

        private

        attr_reader :deprecated_arguments, :deprecated_fields, :experimental_arguments, :experimental_fields,
          :headers, :response

        def collect_headers(data, type, schema_type)
          return unless data.present?

          headers << format(
            HEADER_FORMAT,
            type: type,
            schema_type: schema_type,
            items: data.join(',')
          )
        end
      end
    end
  end
end
