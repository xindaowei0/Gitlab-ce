require 'rails/generators'
require 'rails/generators/migration'

module Gitlab
  module ClickHouse
    class SiphonGenerator < Rails::Generators::Base
      source_root File.expand_path('templates', __dir__)

      desc "Clones a PostgreSQL table to ClickHouse to be used as siphon."

      argument :table_name, type: :string, required: true, desc: "The postgresql table to clone"

      def generate_clone_table_script
        timestamp = Time.current.strftime('%Y%m%d%H%M%S')

        migration_path = "db/click_house/migrate/main/#{timestamp}_create_siphon_#{table_name}.rb"

        template 'siphon_table.rb.template', migration_path
        puts "Generated ClickHouse siphon table migration at: #{migration_path}"
      end

      private

      def clickhouse_table_name
        "siphon_#{table_name}"
      end

      def table_definition
        <<-TEXT.strip_heredoc.chomp
          CREATE TABLE #{clickhouse_table_name}
                ENGINE = MergeTree()
                ORDER BY tuple()
        TEXT
      end
    end
  end
end
