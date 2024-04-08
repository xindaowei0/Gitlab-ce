# frozen_string_literal: true

require 'rails/generators'
require 'rails/generators/active_record'
require 'rails/generators/active_record/migration/migration_generator'

require_relative 'helpers/file_helper'
require_relative '../spec/support/helpers/database/duplicate_indexes'

module Keeps
  # This is an implementation of a ::Gitlab::Housekeeper::Keep. This keep will look for duplicated indexes
  # and it will generate the corresponding files to have the index dropped. For each index to be dropped, the Keep will
  # generate a new migration and its schema migration file. It also updates the `db/schema.sql` for each migration file.
  #
  # This keep uses the test databases to generate a updated version of the schema. Each time the keep is invoked it will
  # recreate the `gitlabhq_test` and `gitlabhq_test_ci` databases.
  #
  # You can run it individually with:
  #
  # ```
  # bundle exec gitlab-housekeeper -d \
  #   -k Keeps::RemoveDuplicatedIndexes
  # ```
  class RemoveDuplicatedIndexes < ::Gitlab::Housekeeper::Keep
    EXCLUSION_TABLES = %w[ci_builds_metadata].freeze
    MIGRATION_TEMPLATE = 'generator_templates/active_record/migration/'
    DEFAULT_REVIEWER_GROUP = 'database'

    def initialize
      ::Gitlab::Application.load_tasks
      ::ActiveRecord::Generators::MigrationGenerator.source_root(MIGRATION_TEMPLATE)

      @indexes_to_drop = {}

      reset_db
      migrate
      load_indexes_to_drop

      super
    end

    def each_change
      indexes_to_drop.each do |table_name, indexes|
        change = build_change(table_name, indexes)
        change.changed_files = []

        indexes.each do |index_to_drop, _|
          puts "Working on index #{index_to_drop.name}"
          migration_name = "drop_#{index_to_drop.name}".truncate(100, omission: '')

          migration_file, migration_number = generate_migration_file(migration_name, table_name, index_to_drop)
          digest_file = generate_migration_digest_file(migration_number)

          change.changed_files << migration_file
          change.changed_files << digest_file
        end

        migrate
        change.changed_files << Pathname.new('db').join('structure.sql').to_s

        yield(change)

        reset_db
      end
    end

    private

    attr_reader :indexes_to_drop

    def load_indexes_to_drop
      clear_connections do
        establish_test_db_connection do |connection|
          schemas_for_connection = Gitlab::Database.gitlab_schemas_for_connection(connection)

          (connection.tables - EXCLUSION_TABLES).sort.each do |table|
            table_schema = Gitlab::Database::GitlabSchema.table_schema(table)

            next unless schemas_for_connection.include?(table_schema)

            result = process_result(Database::DuplicateIndexes.new(table, connection.indexes(table)).duplicate_indexes)

            next if result.empty?

            indexes_to_drop[table] = result
          end
        end
      end
    end

    def build_change(table_name, indexes)
      change = ::Gitlab::Housekeeper::Change.new
      change.title = "Remove duplicated index from #{table_name}".truncate(70, omission: '')
      change.identifiers = [self.class.name.demodulize, table_name]
      change.labels = %w[group::database maintenance::scalability type::maintenance Category:Database]
      change.reviewers = pick_reviewers(table_name, change.identifiers)

      removes_section = indexes.map do |index_to_drop, matching_indexes|
        matching_indexes_table = matching_indexes.map do |idx|
          <<-MARKDOWN.strip
          | `#{idx.name}` | #{idx.columns.map { |col| "`#{col[:name]} #{col[:order]}`" }.join(', ')} |
          MARKDOWN
        end

        <<~MARKDOWN.strip
          Drop `#{index_to_drop.name}` as it's already covered by:
          | Index | Columns |
          | ----- | ------ |
          #{matching_indexes_table.join("\n")}
        MARKDOWN
      end

      change.description = <<~MARKDOWN.chomp
        ## What does this MR do and why?

        Remove duplicated index from `#{table_name}` table.

        ### It removes:

        #{removes_section.join("\n")}

        It is possible that this MR will still need some changes to drop the index from the database.
        Currently, the `gitlab-housekeeper` is not always capable of removing all references, so you must check the diff and pipeline failures to confirm if there are any issues.
        Ensure that the index exists in the production database by checking Joe Bot trough https://console.postgres.ai/gitlab.
        If the index was already removed or if the index it's being removed in another merge request, consider closing this merge request.
      MARKDOWN

      change
    end

    def process_result(duplicated_indexes)
      duplicates_map = Hash.new { |h, k| h[k] = [] }

      duplicated_indexes.each do |index, duplicates|
        duplicates.each do |duplicate|
          duplicates_map[duplicate] << index
        end
      end

      duplicates_map
    end

    def generate_migration_file(migration_name, table_name, index_to_drop)
      generator = ::ActiveRecord::Generators::MigrationGenerator.new([migration_name])
      migration_content = <<~RUBY.strip
        disable_ddl_transaction!

          TABLE_NAME = :#{table_name}
          INDEX_NAME = :#{index_to_drop.name}
          COLUMN_NAMES = #{index_to_drop.columns.map { |col| col[:name].to_sym }}

          def up
            remove_concurrent_index_by_name(TABLE_NAME, INDEX_NAME)
          end

          def down
            add_concurrent_index(TABLE_NAME, COLUMN_NAMES, name: INDEX_NAME)
          end
      RUBY

      migration_file = generator.invoke_all.first
      file_helper = ::Keeps::Helpers::FileHelper.new(migration_file)
      file_helper.rewrite_content_for(:change, migration_content, true)

      ::Gitlab::Housekeeper::Shell.execute('rubocop', '-a', migration_file)

      [migration_file, generator.migration_number]
    end

    def generate_migration_digest_file(migration_number)
      digest = Digest::SHA256.hexdigest(migration_number)
      digest_file = Pathname.new('db').join('schema_migrations', migration_number).to_s

      File.open(digest_file, 'w') { |f| f.write(digest) }

      digest_file
    end

    def pick_reviewers(table_name, identifiers)
      table_info = YAML.safe_load_file("db/docs/#{table_name}.yml", permitted_classes: [Symbol], symbolize_names: true)

      table_info[:feature_categories].filter_map do |feature_category|
        group = groups_helper.group_for_feature_category(feature_category)

        group = groups_helper.group_for_feature_category(DEFAULT_REVIEWER_GROUP) if group['backend_engineers'].empty?

        groups_helper.pick_reviewer(group, identifiers)
      end
    end

    def establish_test_db_connection
      # rubocop:disable Database/EstablishConnection -- We should use test database only
      yield ActiveRecord::Base.establish_connection(ActiveRecord::Base.configurations.find_db_config('test')).connection
      # rubocop:enable Database/EstablishConnection
    end

    def clear_connections
      Gitlab::Database::EachDatabase.each_connection(include_shared: false) do |connection|
        connection.execute(
          <<~SQL
            SELECT pg_terminate_backend(pg_stat_activity.pid)
            FROM pg_stat_activity
            WHERE datname = current_database()
            AND pid <> pg_backend_pid();
          SQL
        )
      end

      ApplicationRecord.clear_all_connections!

      yield
    end

    def reset_db
      clear_connections do
        ApplicationRecord.clear_all_connections!
        ActiveRecord::Tasks::DatabaseTasks.drop_current('test')
        ActiveRecord::Tasks::DatabaseTasks.create_current('test')
        ActiveRecord::Tasks::DatabaseTasks.load_schema_current(ActiveRecord.schema_format, nil, 'test')
      end
    end

    def migrate
      clear_connections do
        ::Gitlab::Housekeeper::Shell.execute({ 'RAILS_ENV' => 'test' }, 'rails', 'db:migrate')
      end
    end

    def groups_helper
      @groups_helper ||= ::Keeps::Helpers::Groups.new
    end
  end
end
