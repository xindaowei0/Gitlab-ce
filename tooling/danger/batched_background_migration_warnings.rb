# frozen_string_literal: true

require_relative 'suggestion'
require 'gitlab/utils/upgrade_path'

module Tooling
  module Danger
    module BatchedBackgroundMigrationWarnings
      include ::Tooling::Danger::Suggestor

      BATCHED_BACKGROUND_MIGRATION_MATCHER = %r{\Alib/gitlab/background_migration/}

      POST_BATCHED_BACKGROUND_PATHS = [
        'db/post_migrate',
        'ee/db/post_migrate',
        'ee/db/geo/post_migrate'
      ].freeze

      CHANGED_FILES_MESSAGE = <<~MESSAGE
      :warning: The following migration classes cannot be deleted or modified yet. Please see
       [deleting batched background migration code](https://docs.gitlab.com/development/database/batched_background_migrations/#deleting-batched-background-migration-code)
       for more information.
      MESSAGE

      def find_batched_background_migrations(file_names)
        feature_branch_migrations = file_names.select { |f| f.match?(BATCHED_BACKGROUND_MIGRATION_MATCHER) }

        return unless feature_branch_migrations.present?

        target_branch = begin
          gitlab.mr_json["target_branch"]
        rescue StandardError
          "master"
        end

        # Grab the post_migrate files from master
        post_migrate_files = fetch_post_migrate_files(target_branch)

        unremovable_batched_background_migrations = []

        feature_migration_classes = extract_migration_classes(feature_branch_migrations)

        feature_branch_migrations.each_with_index do |migration_file, index|
          class_name = feature_migration_classes[index]

          post_migrate_files.each do |post_migrate_file|
            file_content = `git show origin/#{target_branch}:#{post_migrate_file}`

            # Look for the finalized batched background migration that corresponds to the batched
            # background migration class
            next unless migration_finalized_in_file?(file_content, class_name)

            milestone = extract_milestone_from_migraton(file_content)

            upgrade_path = Gitlab::Utils::UpgradePath.new([], milestone)
            next_required_stop = upgrade_path.next_required_stop
            cannot_remove_yet = Gitlab.version_info < next_required_stop

            next unless cannot_remove_yet

            unremovable_batched_background_migrations << {
              batched_background_migration_file: migration_file,
              finalization_migration: finalization_file,
              finalization_milestone: milestone,
              next_required_stop: next_required_stop.to_s
            }

            display_warnings(unremovable_batched_background_migrations)
          end
        end
      end

      private

      def fetch_post_migrate_files(target_branch)
        output_files = `git ls-tree -r --name-only origin/#{target_branch} -- \
        #{POST_BATCHED_BACKGROUND_PATHS.join(' ')}`
        output_files.split("\n")
      end

      def extract_migration_classes(migration_files)
        migration_files.map do |file_path|
          file_basename = File.basename(file_path, '.rb')
          file_basename.split('_').map(&:capitalize).join
        end
      end

      def migration_finalized_in_file?(file_content, class_name)
        file_content.include?(/ensure_batched_background_migration_is_finished/) &&
          (file_content.match?(/(?:migration|migration_name)\s*=?\s*["']#{class_name}["']/i) ||
          file_content.include?("job_class_name: \"#{class_name}\""))
      end

      def extract_milestone_from_migraton(file_content)
        # todo handle failure
        milestone_match[1] if /milestone\s+['"](\d+\.\d+)['"]/i.match?(file_content)
      end

      def display_warnings(unremovable_migrations)
        return unless unremovable_migrations.any?

        warn format(CHANGED_MESSAGE)

        unremovable_migrations.each do |migration|
          markdown(
            "#{migration[:batched_background_migration_file]} finalized in " \
              "#{migration[:finalization_migration]} (#{migration[:finalization_milestone]}) " \
              "can only be removed in/after #{migration[:next_required_stop]}"
          )
        end
      end
    end
  end
end
