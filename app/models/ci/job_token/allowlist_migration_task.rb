# frozen_string_literal: true

module Ci
  module JobToken
    class AllowlistMigrationTask
      include Gitlab::Utils::StrongMemoize
      include Gitlab::InternalEventsTracking

      attr_reader :only_ids, :exclude_ids, :authorized_after

      INPUT_ID_LIMIT = 1000

      def initialize(
        only_ids: nil, exclude_ids: nil, preview: nil, user: nil, output_stream: $stdout,
        authorized_after: nil)
        @only_ids = parse_project_ids(only_ids)
        @exclude_ids = parse_project_ids(exclude_ids)
        @preview = !preview.blank?
        @user = user
        @success_count = 0
        @enforcement_enabled_count = 0
        @failed_projects = []
        @output_stream = output_stream
        @authorized_after = authorized_after
      end

      def execute
        if valid_configuration?
          @output_stream.puts preview_banner if preview_mode?
          @output_stream.puts start_message

          migrate!

          @output_stream.puts finish_message
          @output_stream.puts summary_report
        else
          @output_stream.puts configuration_error_banner
        end
      end

      private

      def migrate!
        if @only_ids.present?
          migrate_batch(@only_ids)
        else
          # First, get project_ids for all projects present in the authorization log
          project_ids = authorization_log_project_ids

          # Migrate in batches
          project_ids.in_groups_of(1000, false) do |project_id_group|
            migrate_batch(project_id_group)
          end

          # Next, enable inbound_job_token_scope_enabled for all remaining
          # projects that don't have the setting already enabled
          enable_enforcement_for_remaining_projects
        end
      end

      def authorization_log_project_ids
        query = Ci::JobToken::Authorization
          .select("accessed_project_id")
          .group(:accessed_project_id)

        query = query.where(last_authorized_at: @authorized_after..) unless @authorized_after.nil?

        query.map(&:accessed_project_id) - @exclude_ids
      end

      def enable_enforcement_for_remaining_projects
        total_count = ProjectCiCdSetting
          .where(inbound_job_token_scope_enabled: false)
          .where.not(project_id: @exclude_ids).count

        if preview_mode?
          @output_stream.puts "\nWould have enabled enforcement for #{total_count} remaining projects\n"
        else
          @output_stream.puts "\nEnabling enforcement for remaining projects\n"
          @output_stream.puts progress_message(@enforcement_enabled_count, total_count)

          ProjectCiCdSetting.where(inbound_job_token_scope_enabled: false)
            .where.not(project_id: @exclude_ids)
            .each_batch do |batch|
              batch_count = batch.count
              batch.update_all(inbound_job_token_scope_enabled: true)

              @enforcement_enabled_count += batch_count

              @output_stream.puts progress_message(@enforcement_enabled_count, total_count)
            end
        end
      end

      def migrate_batch(project_ids)
        Project.where(id: project_ids).preload(:ci_cd_settings).find_each do |project|
          @output_stream.puts migrate_project(project)
        end
      end

      def migrate_project(project)
        if preview_mode?
          "Would have migrated project id: #{project.id}."
        else
          result = perform_migration!(project)

          if result.success?
            @success_count += 1
            "Migrated project id: #{project.id}."
          else
            log_error(project, result.message)
          end
        end
      rescue StandardError => error
        log_error(project, error.message)
      end

      def log_error(project, message)
        @failed_projects << project
        "Error migrating project id: #{project.id}, error: #{message}"
      end

      def perform_migration!(project)
        ::Ci::JobToken::AutopopulateAllowlistService # rubocop:disable CodeReuse/ServiceClass -- This class is not an ActiveRecord model
          .new(project, @user)
          .unsafe_execute!
      end

      def valid_configuration?
        (@only_ids.empty? || @exclude_ids.empty?) &&
          @only_ids.size <= INPUT_ID_LIMIT &&
          @exclude_ids.size <= INPUT_ID_LIMIT
      end

      def preview_mode?
        @preview
      end

      def start_message
        if preview_mode?
          "\nMigrating project(s) in preview mode...\n\n"
        else
          "\nMigrating project(s)...\n\n"
        end
      end

      def finish_message
        if preview_mode?
          "\nMigration complete in preview mode.\n\n"
        else
          "\nMigration complete.\n\n"
        end
      end

      def progress_message(processed_count, total_count)
        "Processed #{processed_count} out of #{total_count} projects.\n"
      end

      def summary_report
        return if preview_mode?

        failure_count = @failed_projects.length
        report_lines = []
        report_lines << "Summary: \n"
        report_lines << "  #{@success_count} project(s) successfully migrated, #{failure_count} error(s) reported.\n"
        report_lines << "  Enforcement enabled for #{@enforcement_enabled_count} project(s).\n"

        if failure_count > 0
          report_lines << "  The following #{failure_count} project id(s) failed to migrate:\n"
          report_lines << "    #{@failed_projects.pluck(:id).join(', ')}" # rubocop:disable Database/AvoidUsingPluckWithoutLimit -- pluck limited by array size
        end

        report_lines.join
      end

      def preview_banner
        banner("PREVIEW MODE ENABLED")
      end

      def configuration_error_banner
        error = if @only_ids.size > INPUT_ID_LIMIT || @exclude_ids.size > INPUT_ID_LIMIT
                  "must contain less than #{INPUT_ID_LIMIT} items"
                else
                  "cannot both be set"
                end

        banner("ERROR: ONLY_PROJECT_IDS and EXCLUDE_PROJECT_IDS #{error}, try again.")
      end

      def parse_project_ids(ids_string)
        return [] if ids_string.blank?

        ids_string.split(',')
          .map(&:strip)
          .map(&:to_i)
          .uniq
      end

      def banner(message)
        output = []
        output << "##########"
        output << "#"
        output << "# #{message}"
        output << "#"
        output << "##########"
        output.join("\n")
      end
    end
  end
end
