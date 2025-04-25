# frozen_string_literal: true

require_relative '../../migration_helpers'

module RuboCop
  module Cop
    module Migration
      # Prevents usage of `enable_lock_retries!` for transactional migrations.
      #
      # @example
      #
      #   # bad
      #   class MyMigration < Gitlab::Database::Migration[2.2]
      #     milestone '18.0'
      #     enable_lock_retries!
      #
      #     def change
      #       add_column :users, :column_id, :smallint
      #     end
      #   end
      #
      #   # good
      #   class MyMigration < Gitlab::Database::Migration[2.2]
      #     milestone '18.0'
      #
      #     def change
      #       add_column :users, :column_id, :smallint
      #     end
      #   end
      class PreventEnablingLockRetriesForTransactionalMigrations < RuboCop::Cop::Base
        include MigrationHelpers

        URL = 'https://docs.gitlab.com/development/migration_style_guide/#transactional-migrations'
        MSG = 'Avoid using `enable_lock_retries! for transactional migrations`. The lock-retry mechanism ' \
          "is enforced by default. Check #{URL} for more details.".freeze

        # @!method enable_lock_retries?(node)
        def_node_matcher :enable_lock_retries?, <<~PATTERN
          `$(send nil? :enable_lock_retries!)
        PATTERN

        # @!method disable_ddl_transaction?(node)
        def_node_matcher :disable_ddl_transaction?, <<~PATTERN
          `(send nil? :disable_ddl_transaction!)
        PATTERN

        def on_class(node)
          return unless in_migration?(node)

          return if disable_ddl_transaction?(node)

          enable_lock_retries?(node) do |match|
            add_offense(match.loc.selector)
          end
        end
      end
    end
  end
end
