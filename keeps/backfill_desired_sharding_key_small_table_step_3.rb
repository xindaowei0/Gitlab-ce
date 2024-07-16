# frozen_string_literal: true
# rubocop: disable Metrics

require_relative '../config/environment'
require 'rubocop'
require 'rails/generators/active_record'
require_relative './helpers/groups'
require_relative './helpers/sharding_key_logic_helper'

Gitlab::Database::Dictionary

module Keeps
  class BackfillDesiredShardingKeySmallTableStep3 < ::Gitlab::Housekeeper::Keep
    GENERATORS = [
      ::DesiredShardingKey::AddNotNullConstraintGenerator,
    ].freeze

    def each_change
      each_entry_with_desired_sharding_key do |entry|
        next if high_traffic_tables.include?(entry.table_name)

        # Backfill must be complete
        next unless entry.desired_sharding_key_migration_job_name.present? &&
          Gitlab::Database::BackgroundMigration::BatchedBackgroundMigrationDictionary.entry(entry.desired_sharding_key_migration_job_name).finalized_by.present?

        sharding_key, _ = entry.desired_sharding_key.first

        # Skip if we've already added a constraint
        next if sharding_key_logic_helper.column_not_nullable?(entry.table_name, sharding_key)

        change = ::Gitlab::Housekeeper::Change.new
        change.changed_files = []

        feature_category = entry.feature_categories.first
        group_data = groups_helper.group_for_feature_category(feature_category)
        next unless group_data.present? && group_data['backend_engineers'].present?

        GENERATORS.each do |generator_class|
          generator_class.source_root('lib/generators/desired_sharding_key/templates')
          generator = generator_class.new(
            ["add_#{entry.table_name}_#{sharding_key}_not_null"],
            table_name: entry.table_name,
            column_name: sharding_key,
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
      "Finalize sharding key backfill for #{table_name}".first(72)
    end

    def merge_request_description(sharding_key:, table_name:, team_label:, backfill_migration:)
      <<~MARKDOWN
      ## What does this MR do and why?

      Finalize sharding key backfill for #{table_name}.

      This table has a
      [desired sharding key](https://docs.gitlab.com/ee/development/database/multiple_databases.html#define-a-desired_sharding_key-to-automatically-backfill-a-sharding_key)
      configured ([view configuration](https://gitlab.com/gitlab-org/gitlab/-/blob/master/db/docs/#{table_name}.yml)).

      This merge request is the last step towards transforming the desired sharding key into a
      [sharding key](https://docs.gitlab.com/ee/development/database/multiple_databases.html#defining-a-sharding-key-for-all-cell-local-tables).

      This involves the following changes:

      - Adding a not null constraint for the sharding key column (`#{sharding_key}`).

      ## How to verify

      We have assigned a random backend engineer from ~"#{team_label}" to review these changes. Please review this merge
      request from a ~backend perspective. The main thing we are looking to verify is that the `#{backfill_migration}`
      batched background migration has been successfully finalized in a previous merge request, and that the constraint
      matches the column specified by the [desired sharding key](https://gitlab.com/gitlab-org/gitlab/-/blob/master/db/docs/#{table_name}.yml)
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
