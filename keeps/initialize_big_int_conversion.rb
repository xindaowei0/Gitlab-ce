# frozen_string_literal: true

# require_relative 'helpers/reviewer_roulette'
require_relative 'helpers/file_helper'
require_relative '../lib/generators/post_deployment_migration/post_deployment_migration_generator'

module Keeps
  # This is an implementation of ::Gitlab::Housekeeper::Keep.
  # This initializes the conversion of bigint columns for a given table.
  #
  # You can run it individually with:
  #
  # ```
  # bundle exec gitlab-housekeeper -d -k Keeps::InitializeBigIntConversion
  # ```
  class InitializeBigIntConversion < ::Gitlab::Housekeeper::Keep
    INTEGER_COLUMNS_FILE = 'db/integer_ids_not_yet_initialized_to_bigint.yml'
    MIGRATION_TEMPLATE = 'generator_templates/active_record/migration/'
    FALLBACK_REVIEWER_FEATURE_CATEGORY = 'database'

    def initialize(...)
      ::PostDeploymentMigration::PostDeploymentMigrationGenerator.source_root(MIGRATION_TEMPLATE)

      reset_db
      migrate

      super
    end

    def each_change
      integer_columns_to_migrate.each do |table_name, columns|
        change = build_change(table_name, columns)
        change.changed_files = []
        migration_file, migration_number = generate_migration_file(table_name, columns)

        change.changed_files << migration_file
        change.changed_files << Pathname.new('db').join('schema_migrations', migration_number).to_s

        migrate

        change.changed_files << Pathname.new('db').join('structure.sql').to_s

        yield(change)

        reset_db
      end
    end

    private

    def integer_columns_to_migrate
      YAML.load_file(INTEGER_COLUMNS_FILE)
    end

    def build_change(table_name, columns)
      change = ::Gitlab::Housekeeper::Change.new
      change.title = "Prepare conversion of #{table_name} to bigint.".truncate(70, omission: '')
      change.identifiers = [self.class.name.demodulize, table_name]
      change.labels = labels(table_name)
      change.reviewers = pick_reviewers(table_name, change.identifiers).uniq

      change.description = <<~MARKDOWN
      Prepare conversion of #{table_name} to bigint for #{columns.join(', ')}

      You can read more about the process for preparing bigint conversion in
      https://docs.gitlab.com/ee/development/database/avoiding_downtime_in_migrations.html#migrating-integer-primary-keys-to-bigint.

      As part of our process we want to ensure all columns are bigint to avoid the rist of overflowing while we continue our growth.
      MARKDOWN

      change
    end

    def labels(table_name)
      table_info = Gitlab::Database::Dictionary.entries.find_by_table_name(table_name)

      group_labels = table_info.feature_categories.flat_map do |feature_category|
        groups_helper.labels_for_feature_category(feature_category)
      end

      group_labels + %w[maintenance::scalability type::maintenance Category:Database]
    end

    def pick_reviewers(table_name, identifiers)
      table_info = Gitlab::Database::Dictionary.entries.find_by_table_name(table_name)

      table_info.feature_categories.map do |feature_category|
        groups_helper.pick_reviewer_for_feature_category(feature_category, identifiers,
          fallback_feature_category: FALLBACK_REVIEWER_FEATURE_CATEGORY)
      end
    end

    def generate_migration_file(table_name, columns)
      migration_name = "initialize_conversion_of_#{table_name}_to_bigint".truncate(100, omission: '')
      generator = ::PostDeploymentMigration::PostDeploymentMigrationGenerator.new([migration_name])
      migration_content = <<~RUBY.strip
        disable_ddl_transaction!

          TABLE_NAME = :#{table_name}
          COLUMNS = %i[#{columns.join(' ')}]

          def up
            initialize_conversion_of_integer_to_bigint(TABLE_NAME, COLUMNS)
          end

          def down
            revert_initialize_conversion_of_integer_to_bigint(TABLE_NAME, COLUMNS)
          end
      RUBY

      migration_file = generator.invoke_all.first
      file_helper = ::Keeps::Helpers::FileHelper.new(migration_file)
      file_helper.replace_method_content(:change, migration_content, strip_comments_from_file: true)

      ::Gitlab::Housekeeper::Shell.execute('rubocop', '-a', migration_file)

      [migration_file, generator.migration_number]
    end

    def migrate
      ::Gitlab::Housekeeper::Shell.execute('rails', 'db:migrate', env: { 'RAILS_ENV' => 'test' })
    end

    def reset_db
      ApplicationRecord.clear_all_connections!
      ::Gitlab::Housekeeper::Shell.execute('rails', 'db:reset', env: { 'RAILS_ENV' => 'test' })
    end

    def groups_helper
      @groups_helper ||= ::Keeps::Helpers::Groups.new
    end
  end
end
