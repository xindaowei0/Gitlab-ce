# frozen_string_literal: true

require 'rails/generators'
require 'rails/generators/active_record/migration'

module Gitlab
  module Database
    class BigintConversionGenerator < Rails::Generators::Base
      include ActiveRecord::Generators::Migration

      source_root File.expand_path("templates", __dir__)
      class_option :table, type: :string, required: true,
        desc: "Target table"
      class_option :columns, type: :string, required: true, default: 'id',
        desc: "Columns to convert to bigint"
      class_option :schema, type: :string, required: true, default: 'gitlab_main',
        desc: "Target schema for backfill"

      def create_initialzie_migrations
        migration_template('../templates/initialize.rb.template', initialize_file_name)
        migration_template('../templates/queue_backfill.rb.template', queue_backfill_file_name)
      end

      private

      def initialize_file_name
        post_migration_file_path(
          "initialize_bigint_conversion_for_#{table_file_name}_on_#{column_file_names}.rb"
        )
      end

      def queue_backfill_file_name
        post_migration_file_path(
          "queue_backfill_bigint_conversion_for_#{table_file_name}_on_#{column_file_names}.rb"
        )
      end

      def post_migration_file_path(name)
        File.join(db_migrate_path, name)
      end

      def db_migrate_path
        super.sub('migrate', 'post_migrate')
      end

      def table
        options[:table]
      end

      def columns
        options[:columns].split(',')
      end

      def schema
        options[:schema]
      end

      def table_file_name
        table.gsub(/^_/, '')
      end

      def column_file_names
        columns[0..1].join('_')
      end
    end
  end
end
