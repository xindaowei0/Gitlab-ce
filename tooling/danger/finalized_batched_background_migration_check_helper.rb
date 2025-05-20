# frozen_string_literal: true

module Tooling
  module Danger
    module FinalizedBatchedBackgroundMigrationCheckHelper
      POST_MIGRATE_PATH = [
        'db/post_migrate',
        'ee/db/post_migrate',
        'ee/db/geo/post_migrate'
      ].freeze

      def requirements(added_files)
        post_migrate_migrations = added_files.select { |f| f.match?(%r{^(?:#{POST_MIGRATE_PATH.join('|')})/.+$}) }

        return if post_migrate_migrations.empty?

        errors = []

        post_migrate_migrations.each do |file_path|
          file_content = File.read(file_path)
          errors << use_of_constants_for_job_class_name?(file_path, file_content)
          errors << more_than_one_migration?(file_path, file_content)
        end
        display_errors(errors.compact)
      end

      # Ensure the value of job_class_name is not a constant
      def use_of_constants_for_job_class_name?(file_path, file_content)
        return unless file_content.match?(/job_class_name:\s*(?!['"])([A-Z][A-Za-z0-9_]*)/i)

        { file: file_path,
          message: "The value of job_class_name should not be a constant, \
           use the batched background class name string directly" }
      end

      # Ensure there's no more than 1 finalized batched background migration per file
      def more_than_one_migration?(file_path, file_content)
        occurrences = file_content.scan(/ensure_batched_background_migration_is_finished/).count
        return unless occurrences > 1

        { file: file_path, message: "There can only be one finalized batched background migration per file" }
      end

      def display_errors(errors)
        return if errors.empty?

        failure_messages = errors.map do |error|
          "**#{error[:file]}**: #{error[:message]}"
        end

        return unless failure_messages.any?

        fail(failure_messages)
      end
    end
  end
end
