# frozen_string_literal: true

module Gitlab
  module Database
    module Migrations
      module SchemaCacheMixin
        extend ActiveSupport::Concern

        %i[
          add_column rename_column add_reference
          change_table create_table change_column
          change_column_default change_column_null
        ].each do |method_name|
          define_method method_name do |*args, **options, &block|
            super(*args, **options, &block)
            table_name = args.first.to_s
            reset_column_information_for(table_name)
          end
        end

        private

        def reset_column_information_for(table_name)
          # rubocop:disable Database/MultipleDatabases -- Migrations don't subclass ApplicationRecord
          # ActiveRecord::Base is used here to find all subclasses.
          ActiveRecord::Base.descendants.each do |model|
            model.reset_column_information if model.table_name.to_s == table_name.to_s
          end
          # rubocop:enable Database/MultipleDatabases
        end
      end
    end
  end
end
