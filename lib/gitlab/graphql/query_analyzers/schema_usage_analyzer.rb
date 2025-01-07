# frozen_string_literal: true

module Gitlab
  module Graphql
    module QueryAnalyzers
      class SchemaUsageAnalyzer < GraphQL::Analysis::Analyzer
        IGNORED_FIELDS = %w[edges nodes node pageInfo startCursor endCursor hasNextPage hasPreviousPage].freeze
        SET_LIMIT = 250

        Result = Struct.new(
          :used_fields,
          :used_arguments,
          :used_experimental_fields,
          :used_experimental_arguments,
          :used_deprecated_fields,
          :used_deprecated_arguments,
          keyword_init: true
        )

        class << self
          def result
            if stored_result.nil?
              Gitlab::ErrorTracking.track_and_raise_for_dev_exception(
                RuntimeError.new("#{name} has not run")
              )
            end

            stored_result || {}
          end

          private

          def stored_result
            Gitlab::SafeRequestStore[:graphql_usage_analyzer_result]
          end
        end

        def initialize(_query_or_multiplex)
          super

          @result = Result.new(
            used_fields: Set.new,
            used_arguments: Set.new,
            used_experimental_fields: Set.new,
            used_experimental_arguments: Set.new,
            used_deprecated_fields: Set.new,
            used_deprecated_arguments: Set.new
          )
        end

        def analyze?
          Feature.enabled?(:graphql_schema_usage_analyzer, subject.context[:current_user])
        end

        def on_leave_field(_node, _parent, visitor)
          process_field(visitor.field_definition, visitor.parent_type_definition)
        end

        def on_leave_argument(_node, _parent, visitor)
          process_argument(visitor.argument_definition)
        end

        def result
          Gitlab::SafeRequestStore[:graphql_usage_analyzer_result] = @result.to_h
        end

        private

        def process_field(field, parent_type)
          return if field.introspection? || field.graphql_name.in?(IGNORED_FIELDS)

          field_name = "#{parent_type.graphql_name}.#{field.graphql_name}"

          add(@result.used_fields, field_name)

          return unless field.try(:deprecated?) || field.try(:experimental?)

          if field.experimental?
            add(@result.used_experimental_fields, field_name)
          else
            add(@result.used_deprecated_fields, field_name)
          end
        end

        def process_argument(argument)
          argument_name = argument.path

          add(@result.used_arguments, argument_name)

          return unless argument.try(:deprecated?) || argument.try(:experimental?)

          if argument.experimental?
            add(@result.used_experimental_arguments, argument_name)
          else
            add(@result.used_deprecated_arguments, argument_name)
          end
        end

        def add(set, value)
          set << value unless set.size >= SET_LIMIT
        end
      end
    end
  end
end
