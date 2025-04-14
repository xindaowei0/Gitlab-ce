# frozen_string_literal: true

module Gitlab
  module Database
    module MigrationHelpers
      module SiphonSchemaWriter
        TYPE_TO_GENERIC_TYPE = {
          "bigint" => 'int64'
        }.freeze

        def add_column(table_name, column_name, type, **options)
          ret = super
          # Check for reversed migration via `change`
          return unless ret.nil? || (ret.is_a?(Array) && ret[0][0] != :remove_column)

          change = {
            table: table_name,
            schema: connection.current_schema,
            operation: {
              identifier: 'add_column',
              name: column_name,
              type: TYPE_TO_GENERIC_TYPE[type.to_s],
              default: options[:default]
            }.compact
          }

          puts Gitlab::Json.pretty_generate(change) # rubocop: disable  Rails/Output -- test
        end

        def remove_column(table_name, column_name, type = nil, **options)
          ret = super

          # Check for reversed migration via `change`
          return unless ret.nil? || (ret.is_a?(Array) && ret[0][0] != :add_column)

          change = {
            table: table_name,
            schema: connection.current_schema,
            operation: {
              identifier: 'remove_column',
              name: column_name,
              type: TYPE_TO_GENERIC_TYPE[type.to_s],
              default: options[:default]
            }.compact
          }

          puts Gitlab::Json.pretty_generate(change) # rubocop: disable  Rails/Output -- test
        end
      end
    end
  end
end
