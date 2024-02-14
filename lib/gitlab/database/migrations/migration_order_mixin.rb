# frozen_string_literal: true

# The patch to load_migration rolls back to Rails 6.1 behavior:
#
# https://github.com/rails/rails/blob/v6.1.4.3/activerecord/lib/active_record/migration.rb#L1044
#
# It fixes the tests that relies on the fact that the same constants have the same object_id.
# For example to make sure that stub_const works correctly.
#
# It overrides the new behavior that removes the constant first:
#
# https://github.com/rails/rails/blob/v7.0.5/activerecord/lib/active_record/migration.rb#L1054

module Gitlab
  module Database
    module Migrations
      module MigrationOrderMixin
        module MigrationProxyOverrides
          def version
            migration.version
          end

          def milestone
            migration.try(:milestone)
          end

          private

          def type_from_path(path)
            dir = File.dirname(path)
            return :post if dir.match?(%r{db/(geo/|embedding/)?post_migrate})
            return :regular if dir.match?(%r{db/(geo/|embedding/)?migrate})

            raise 'unknown migration path'
          end

          def load_migration
            require(File.expand_path(filename))

            if name.constantize < Gitlab::Database::Migration[2.2]
              name.constantize.new(name, self[:version], type_from_path(filename))
            else
              name.constantize.new(name, self[:version])
            end
          end
        end

        def self.patch!
          ActiveRecord::MigrationProxy.prepend(MigrationProxyOverrides)
        end
      end
    end
  end
end
