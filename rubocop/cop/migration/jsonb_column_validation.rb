# frozen_string_literal: true

require_relative '../../migration_helpers'
module RuboCop
  module Cop
    module Migration
      # Ensures JSONB columns have corresponding JSON schema files
      #
      # @example
      #   # bad - JSONB column without schema file
      #   add_column :users, :preferences, :jsonb
      #
      #   # good - JSONB column with schema file named table_column.json
      #   # For add_column :users, :preferences, :jsonb -> users_preferences.json
      #   add_column :users, :preferences, :jsonb
      #
      class JsonbColumnValidation < RuboCop::Cop::Base
        MSG = 'JSONB columns require schema validation with a size limit in ' \
          '`app/validators/json_schemas/table_name_column_name.json`. ' \
          'See https://docs.gitlab.com/development/migration_style_guide/#storing-json-in-database'

        # @!method add_jsonb_column?(node)
        def_node_matcher :add_jsonb_column?, <<~PATTERN
          (send nil? :add_column (sym $_) (sym $_) (sym :jsonb) ...)
        PATTERN

        # @!method table_jsonb_column?(node)
        def_node_matcher :table_jsonb_column?, <<~PATTERN
          (send (lvar $_) :jsonb (sym $_) ...)
        PATTERN

        def on_send(node)
          # Handle direct add_column calls
          # Example: add_column :users, :preferences, :jsonb, default: {}, null: false
          add_jsonb_column?(node) do |table_name, column_name|
            check_schema_file_exists(node, table_name, column_name)
          end

          # Handle t.jsonb calls within create_table/change_table blocks
          # Example: create_table :users do |t|
          #            t.jsonb :preferences, default: {}
          #          end
          table_jsonb_column?(node) do |_table_var, column_name|
            table_name = node.parent.parent.send_node.first_argument.value
            check_schema_file_exists(node, table_name, column_name)
          end
        end

        alias_method :on_csend, :on_send

        private

        def check_schema_file_exists(node, table_name, column_name)
          expected_filename = "#{table_name}_#{column_name}.json"
          expected_path = File.join(rails_root, 'app', 'validators', 'json_schemas', expected_filename)

          return if File.exist?(expected_path)

          add_offense(node.loc.selector)
        end

        def rails_root
          @rails_root ||= File.expand_path('../../..', __dir__)
        end
      end
    end
  end
end
