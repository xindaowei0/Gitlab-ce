# frozen_string_literal: true
# rubocop: disable Metrics

require_relative '../config/environment'
require 'rubocop'
require 'rails/generators/active_record'
require_relative './helpers/groups'
require_relative './helpers/sharding_key_logic_helper'

Gitlab::Database::Dictionary

module Keeps
  class BackfillDesiredShardingKeyLargeTableStep3 < ::Gitlab::Housekeeper::Keep
    include Gitlab::Database::MigrationHelpers # For FK/check constraint naming methods

    GENERATORS = [
      ::DesiredShardingKey::AddIndexGenerator,
      ::DesiredShardingKey::AddForeignKeyGenerator,
      ::DesiredShardingKey::AddNotNullConstraintGenerator,
      ::DesiredShardingKey::PrepareConstraintValidationGenerator
    ].freeze

    def each_change
      each_entry_with_desired_sharding_key do |entry|
        next unless high_traffic_tables.include?(entry.table_name)

        # Backfill must be complete
        next unless entry.desired_sharding_key_migration_job_name.present? &&
          Gitlab::Database::BackgroundMigration::BatchedBackgroundMigrationDictionary.entry(entry.desired_sharding_key_migration_job_name).finalized_by.present?

        sharding_key, config = entry.desired_sharding_key.first
        sharding_key_referenced_table = config['references']

        # Skip if we've already added a constraint. If there's a not null constraint, assume
        # this keep added it and there's also a FK.
        next if sharding_key_logic_helper.column_not_nullable?(entry.table_name, sharding_key)

        change = ::Gitlab::Housekeeper::Change.new
        change.changed_files = []

        feature_category = entry.feature_categories.first
        group_data = groups_helper.group_for_feature_category(feature_category)
        next unless group_data.present? && group_data['backend_engineers'].present?

        GENERATORS.each do |generator_class|
          generator_class.source_root('lib/generators/desired_sharding_key/templates')
          generator = generator_class.new(
            ["add_#{entry.table_name}_#{sharding_key}_constraints"], # This name doesn't appear to get used anywhere
            table_name: entry.table_name,
            column_name: sharding_key,
            index_name: "index_#{entry.table_name}_on_#{sharding_key}".first(63),
            foreign_key_name: concurrent_foreign_key_name(entry.table_name, sharding_key),
            not_null_constraint_name: not_null_constraint_name(entry.table_name, sharding_key),
            referenced_table_name: sharding_key_referenced_table,
            validate_constraint: false,
            post_migrate: true,
            force: true
          )

          generated_files = generator.invoke_all

          digest = Digest::SHA256.hexdigest(generator.migration_number)
          digest_file = Pathname.new('db').join('schema_migrations', generator.migration_number.to_s).to_s
          File.open(digest_file, 'w') { |f| f.write(digest) }

          change.changed_files += [*generated_files, digest_file].compact
        end

        ::Gitlab::Housekeeper::Shell.rubocop_autocorrect(change.changed_files)

        ::Gitlab::Housekeeper::Shell.execute('./scripts/regenerate-schema')
        change.changed_files << 'db/structure.sql'

        change.title = merge_request_title(sharding_key: sharding_key, table_name: entry.table_name)
        change.description = merge_request_description(
          sharding_key: sharding_key,
          table_name: entry.table_name,
          team_label: group_data['label'],
          backfill_migration: entry.desired_sharding_key_migration_job_name
        )
        change.identifiers = [self.class.name.demodulize, entry.table_name]
        change.reviewers = [groups_helper.pick_reviewer(group_data, change.identifiers)]
        change.labels = [
          'database',
          'maintenance::scalability',
          group_data['label']
        ].compact

        yield(change)
      end
    end

    private

    def merge_request_title(sharding_key:, table_name:)
      "Add constraints for #{table_name} sharding key".first(72)
    end

    def merge_request_description(sharding_key:, table_name:, team_label:, backfill_migration:)
      <<~MARKDOWN
      ## What does this MR do and why?

      Add constraints for #{table_name} sharding key.

      This table has a
      [desired sharding key](https://docs.gitlab.com/ee/development/database/multiple_databases.html#define-a-desired_sharding_key-to-automatically-backfill-a-sharding_key)
      configured ([view configuration](https://gitlab.com/gitlab-org/gitlab/-/blob/master/db/docs/#{table_name}.yml)).

      This merge request is the third step towards transforming the desired sharding key into a
      [sharding key](https://docs.gitlab.com/ee/development/database/multiple_databases.html#defining-a-sharding-key-for-all-cell-local-tables).

      This involves the following changes:

      - Synchrounously adding the index that was added [asynchronously](https://docs.gitlab.com/ee/development/database/adding_database_indexes.html#create-indexes-asynchronously)
        when the column was added.
      - Adding foreign key and not null constraints, without validating them.
      - Scheduling asynchronous validation of the foreign key and not null constraints.

      Once the asynchronous validation has completed, another merge request will be created to validate the constraints
      syncrhonously.

      ## How to verify

      We have assigned a random backend engineer from ~"#{team_label}" to review these changes. Please review this merge
      request from a ~backend perspective. The main thing we are looking to verify is that the index and contraints match
      the column specified by the [desired sharding key](https://gitlab.com/gitlab-org/gitlab/-/blob/master/db/docs/#{table_name}.yml)
      configuration.

      When you are finished, please:

      1. Trigger the [database testing pipeline](https://docs.gitlab.com/ee/development/database/database_migration_pipeline.html)
         as instructed by Danger.
      1. Request a review from the ~backend maintainer and ~database reviewer suggested by Danger.

      If you have any questions or concerns, reach out to @tigerwnz or @manojmj.

      This merge request was generated by a once off keep implemented in
      https://gitlab.com/gitlab-org/gitlab/-/merge_requests/143774
      MARKDOWN
    end

    def high_traffic_tables
      @high_traffic_tables ||= YAML.load_file(Rails.root.join('rubocop', 'rubocop-migrations.yml')).dig('Migration/UpdateLargeTable', 'HighTrafficTables').map(&:to_s)
    end

    def groups_helper
      @groups_helper ||= Keeps::Helpers::Groups.new
    end

    def sharding_key_logic_helper
      @sharding_key_logic_helper ||= Keeps::Helpers::ShardingKeyLogicHelper.new
    end

    def each_entry_with_desired_sharding_key
      Gitlab::Database::Dictionary.entries.each do |entry|
        next unless entry.desired_sharding_key.present?

        yield(entry)
      end
    end
  end
end
