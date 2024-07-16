# frozen_string_literal: true
# rubocop: disable Metrics

require_relative '../config/environment'
require 'rubocop'
require 'rails/generators/active_record'
require_relative './helpers/groups'

Gitlab::Database::Dictionary

# Rails seems to only look at the directory the current
# migration is being placed in when avoiding number clashes.
class << ActiveRecord::Generators::Base
  def next_migration_number(_)
    next_migration_number = [
      current_migration_number('db/migrate'),
      current_migration_number('db/post_migrate')
    ].max + 1

    ActiveRecord::Migration.next_migration_number(next_migration_number)
  end
end

module Keeps
  class BackfillDesiredShardingKeyLargeTable < ::Gitlab::Housekeeper::Keep
    GENERATORS = [
      ::DesiredShardingKey::AddColumnGenerator,
      ::DesiredShardingKey::PrepareIndexGenerator,
      ::DesiredShardingKey::AddShardingKeyAssignmentTriggerGenerator,
      ::DesiredShardingKey::QueueBackfillMigrationGenerator
    ].freeze

    def each_change
      each_entry_with_desired_sharding_key do |entry|
        next unless high_traffic_tables.include?(entry.table_name)

        # Backfill already in progress/complete
        next if entry.desired_sharding_key_migration_job_name.present?

        change = ::Gitlab::Housekeeper::Change.new
        change.changed_files = []

        feature_category = entry.feature_categories.first
        group_data = groups_helper.group_for_feature_category(feature_category)
        next unless group_data.present? && group_data['backend_engineers'].present?

        desired_sharding_key = entry.desired_sharding_key
        next unless desired_sharding_key.size == 1 # TODO multiple sharding keys

        sharding_key, config = desired_sharding_key.first
        sharding_key_referenced_table = config['references']
        backfill_via = config.dig('backfill_via', 'parent')
        next if config['awaiting_backfill_on_parent'] == true

        # TODO backfill from main -> ci
        gitlab_schema = ::Gitlab::Database::GitlabSchema.table_schema(entry.table_name).to_s
        next unless gitlab_schema == Gitlab::Database::Dictionary.entry(sharding_key_referenced_table).gitlab_schema

        # TODO models with non-default primary keys
        next unless entry.classes.first.constantize.primary_key == 'id'

        first_migration_number = nil
        migration_name = "backfill_#{entry.table_name}_#{sharding_key}"
        index_name = "index_#{entry.table_name}_on_#{sharding_key}".first(63)

        GENERATORS.each do |generator_class|
          generator_class.source_root('lib/generators/desired_sharding_key/templates')
          generator = generator_class.new(
            [migration_name],
            table_name: entry.table_name,
            column_name: sharding_key,
            index_name: index_name,
            referenced_table_name: sharding_key_referenced_table,
            backfill_via_table: backfill_via['table'],
            backfill_via_column: backfill_via['sharding_key'],
            backfill_via_foreign_key: backfill_via['foreign_key'],
            feature_category: feature_category,
            gitlab_schema: gitlab_schema,
            first_migration_number: first_migration_number,
            finalize_after: Date.today.change(day: 22).next_month, # Small tables should be fast, and not need a required stop
            force: true
          )

          generated_files = generator.invoke_all

          first_migration_number ||= generator.migration_number

          digest = Digest::SHA256.hexdigest(generator.migration_number)
          digest_file = Pathname.new('db').join('schema_migrations', generator.migration_number.to_s).to_s
          File.open(digest_file, 'w') { |f| f.write(digest) }

          change.changed_files += [*generated_files, digest_file, "lib/gitlab/background_migration/#{migration_name}.rb"].compact
        end

        ::Gitlab::Housekeeper::Shell.rubocop_autocorrect(change.changed_files)

        ::Gitlab::Housekeeper::Shell.execute('./scripts/regenerate-schema')
        change.changed_files << 'db/structure.sql'

        dictionary_data = entry.data.dup
        dictionary_data['desired_sharding_key_migration_job_name'] = migration_name.camelize
        File.write(entry.file_path, dictionary_data.to_yaml)
        change.changed_files << entry.file_path

        change.title = merge_request_title(sharding_key: sharding_key, table_name: entry.table_name)
        change.description = merge_request_description(sharding_key: sharding_key, table_name: entry.table_name, team_label: group_data['label'])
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
      "Add and backfill #{sharding_key} for #{table_name}".first(72)
    end

    def merge_request_description(sharding_key:, table_name:, team_label:)
      <<~MARKDOWN
      ## What does this MR do and why?

      Add and backfill #{sharding_key} for #{table_name}.

      This table has a
      [desired sharding key](https://docs.gitlab.com/ee/development/database/multiple_databases.html#define-a-desired_sharding_key-to-automatically-backfill-a-sharding_key)
      configured ([view configuration](https://gitlab.com/gitlab-org/gitlab/-/blob/master/db/docs/#{table_name}.yml)).

      This merge request is the first step towards transforming the desired sharding key into a
      [sharding key](https://docs.gitlab.com/ee/development/database/multiple_databases.html#defining-a-sharding-key-for-all-cell-local-tables).

      This involves the following changes:

      - Adding a new column that will serve as the sharding key (along with the relevant asynchronous index).
      - Populating the sharding key when new records are created by adding a database function and trigger.
      - Scheduling a [batched background migration](https://docs.gitlab.com/ee/development/database/batched_background_migrations.html)
        to set the sharding key for existing records.

      Once the background migration has completed, a second merge request will be created to finalize the background
      migration, and add a foreign key and not null constraint.

      ## How to verify

      We have assigned a random backend engineer from ~"#{team_label}" to review these changes. Please review this merge
      request from a ~backend perspective. The main thing we are looking to verify is that the added column and association
      match the values specified by the [desired sharding key](https://gitlab.com/gitlab-org/gitlab/-/blob/master/db/docs/#{table_name}.yml)
      configuration and that backfilling the column from this other table makes sense in the context of this feature.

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

    def each_entry_with_desired_sharding_key
      Gitlab::Database::Dictionary.entries.each do |entry|
        next unless entry.desired_sharding_key.present?

        yield(entry)
      end
    end
  end
end
