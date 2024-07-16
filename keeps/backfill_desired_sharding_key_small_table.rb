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
  class BackfillDesiredShardingKeySmallTable < ::Gitlab::Housekeeper::Keep
    GENERATORS = [
      ::DesiredShardingKey::AddColumnGenerator,
      ::DesiredShardingKey::AddIndexGenerator,
      ::DesiredShardingKey::AddForeignKeyGenerator,
      ::DesiredShardingKey::AddShardingKeyAssignmentTriggerGenerator,
      ::DesiredShardingKey::QueueBackfillMigrationGenerator
    ].freeze

    # These templates only exist in this branch, so to make them available when the housekeeper
    # switches branches we need to load them here. See #template and #migration_template in the generator classes.
    TEMPLATES = {
      'add_column_migration.template' => File.binread('./lib/generators/desired_sharding_key/templates/add_column_migration.template'),
      'add_foreign_key_migration.template' => File.binread('./lib/generators/desired_sharding_key/templates/add_foreign_key_migration.template'),
      'add_index_migration.template' => File.binread('./lib/generators/desired_sharding_key/templates/add_index_migration.template'),
      'prepare_index_migration.template' => File.binread('./lib/generators/desired_sharding_key/templates/prepare_index_migration.template'),
      'prepare_constraint_validation_migration.template' => File.binread('./lib/generators/desired_sharding_key/templates/prepare_constraint_validation_migration.template'),
      'add_not_null_constraint_migration.template' => File.binread('./lib/generators/desired_sharding_key/templates/add_not_null_constraint_migration.template'),
      'add_sharding_key_assignment_trigger_migration.template' => File.binread('./lib/generators/desired_sharding_key/templates/add_sharding_key_assignment_trigger_migration.template'),
      'batched_background_migration_dictionary.template' => File.binread('./lib/generators/desired_sharding_key/templates/batched_background_migration_dictionary.template'),
      'batched_background_migration_job_spec.template' => File.binread('./lib/generators/desired_sharding_key/templates/batched_background_migration_job_spec.template'),
      'batched_background_migration_job.template' => File.binread('./lib/generators/desired_sharding_key/templates/batched_background_migration_job.template'),
      'queue_batched_background_migration_spec.template' => File.binread('./lib/generators/desired_sharding_key/templates/queue_batched_background_migration_spec.template'),
      'queue_batched_background_migration.template' => File.binread('./lib/generators/desired_sharding_key/templates/queue_batched_background_migration.template'),
      'validate_not_null_constraint_migration.template' => File.binread('./lib/generators/desired_sharding_key/templates/validate_not_null_constraint_migration.template'),
      'validate_foreign_key_migration.template' => File.binread('./lib/generators/desired_sharding_key/templates/validate_foreign_key_migration.template')
    }.freeze

    def each_change
      each_entry_with_desired_sharding_key do |entry|
        next if high_traffic_tables.include?(entry.table_name)
        next if [
          'approval_group_rules_users', 'approval_group_rules_protected_branches',
          'audit_events_streaming_event_type_filters', 'audit_events_streaming_headers',
          'design_management_repositories', 'design_management_designs',
          'boards_epic_board_labels', 'boards_epic_board_positions',
          'boards_epic_lists', 'boards_epic_user_preferences', 'wiki_page_slugs',
          'packages_build_infos', 'merge_requests_compliance_violations',
          'agent_activity_events', 'dora_daily_metrics',
          'design_management_versions', 'remote_development_agent_configs',
          'dast_pre_scan_verifications', 'user_achievements', 'ml_experiment_metadata', 'dast_profiles_tags',
          'operations_strategies', 'vulnerability_user_mentions', 'draft_notes',
          'project_relation_exports', 'terraform_state_versions', 'dast_site_profile_secret_variables',
          'merge_request_assignees', 'vulnerability_state_transitions', 'merge_request_assignment_events',
          'operations_feature_flags_issues', 'vulnerability_merge_request_links',
          'packages_debian_group_distribution_keys', 'dast_site_validations', 'packages_debian_publications',
          'release_links', 'status_check_responses', 'epic_user_mentions', 'merge_request_blocks',
          'operations_strategies_user_lists', 'packages_debian_project_distribution_keys',
          'sbom_occurrences_vulnerabilities', 'vulnerability_issue_links', 'related_epic_links',
          'packages_conan_metadata', 'merge_request_context_commits', 'issue_links',
          'external_status_checks_protected_branches', 'merge_request_review_llm_summaries', 'vulnerability_flags',
          'vulnerability_findings_remediations', 'protected_tag_create_access_levels', 'epic_issues',
          'vulnerability_finding_signatures', 'merge_request_reviewers', 'vulnerability_finding_evidences',
          'packages_maven_metadata', 'vulnerability_external_issue_links', 'merge_requests_closing_issues',
          'ml_model_metadata', 'packages_dependency_links', 'ml_candidate_metadata', 'packages_debian_project_components',
          'packages_debian_project_architectures', 'packages_debian_group_components', 'packages_debian_group_architectures'
        ].include?(entry.table_name)

        next unless entry.table_name == ''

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
            post_migrate: true,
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
        change.reviewers = nil #[groups_helper.pick_reviewer(group_data, change.identifiers)]
        change.labels = [
          'database',
          'maintenance::scalability',
          'type::maintenance',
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

      This involves three changes:

      - Adding a new column that will serve as the sharding key (along with the relevant index and foreign key).
      - Populating the sharding key when new records are created by adding a database function and trigger.
      - Scheduling a [batched background migration](https://docs.gitlab.com/ee/development/database/batched_background_migrations.html)
        to set the sharding key for existing records.

      Once the background migration has completed, a second merge request will be created to finalize the background
      migration and validate the not null constraint.

      ## How to verify

      We have assigned a random backend engineer from ~"#{team_label}" to review these changes. Please review this merge
      request from a ~backend perspective. The main thing we are looking to verify is that the added column and association
      match the values specified by the [desired sharding key](https://gitlab.com/gitlab-org/gitlab/-/blob/master/db/docs/#{table_name}.yml)
      configuration and that backfilling the column from this other table makes sense in the context of this feature.

      When you are finished, please:

      1. Trigger the [database testing pipeline](https://docs.gitlab.com/ee/development/database/database_migration_pipeline.html)
         as instructed by Danger.
      1. Request a review from the ~backend maintainer and ~database reviewer suggested by Danger.

      If you have any questions or concerns, reach out to `@tigerwnz` or @manojmj.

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
