# frozen_string_literal: true

require_relative '../../migration_helpers'

module RuboCop
  module Cop
    module BackgroundMigration
      # Cop to recommend migrating all integer IDs in the table to bigint
      class MigrateIntColumnsToBigint < RuboCop::Cop::Base
        include MigrationHelpers

        MSG = <<-MESSAGE.delete("\n").squeeze(' ').strip
          Since this migration does a full table scan, it is good to prepare for migrating integer IDs (if any) in this table to bigint.
          "Preparation Steps:
          1. Run `rails g migration:add_bigint_columns --table_name=users --migration_number=%{version}`
          2. Above generator will initialize the conversation of int IDs by creating necessary columns and triggers.
             If there are no integer IDs, the generator will not create any migrations and this cop can be disabled.
          3. On generator creating the initialize migration, ignore those new bigint ID columns from the model.
          4. Update this migration to backfill the new generated bigint columns.
        MESSAGE

        BACKFILL_MIGRATION_NAME = 'CopyColumnUsingBackgroundMigrationJob'

        def_node_matcher :batched_background_migration_name_node, <<~PATTERN
          `(send nil? :queue_batched_background_migration $_ ...)
        PATTERN

        def_node_matcher :migration_constant_value, <<~PATTERN
          `(casgn nil? %const_name ({sym|str} $_))
        PATTERN

        RESTRICT_ON_SEND = [:backfill_conversion_of_integer_to_bigint].freeze

        def_node_search :backfill_conversion_of_integer_to_bigint?, <<~PATTERN
          (:send nil? :backfill_conversion_of_integer_to_bigint ...)
        PATTERN

        def on_class(node)
          return unless in_migration?(node)

          migration_name_node = batched_background_migration_name_node(node)
          return unless migration_name_node

          migration_name = if migration_name_node.const_name.present?
                             migration_constant_value(node, const_name: migration_name_node.const_name.to_sym)
                           else
                             migration_name_node.value
                           end

          return unless migration_name == BACKFILL_MIGRATION_NAME

          add_offense(node, message: format(MSG, version: version(node)))
        end

        def on_send(node)
          return unless in_migration?(node)

          add_offense(node, message: format(MSG, version: version(node)))
        end
      end
    end
  end
end
