# frozen_string_literal: true

module Tasks
  module Ci
    class AllowlistMigrationTask
      BATCH_SIZE = 1000

      def initialize
        @only_ids = parse_project_ids(ENV['ONLY_PROJECT_IDS'])
        @exclude_ids = parse_project_ids(ENV['EXCLUDE_PROJECT_IDS'])
        @preview = !ENV['PREVIEW'].blank?
        @user = Users::Internal.admin_bot
      end

      def migrate!
        if project_ids_to_migrate.empty?
          no_project_to_migrate_notice
        else
          if preview?
            puts "\nMigrating #{project_ids_to_migrate.size} project(s) in preview mode...\n\n"
          else
            puts "\nMigrating #{project_ids_to_migrate.size} project(s)...\n\n"
          end

          Project.where(id: project_ids_to_migrate).find_in_batches(batch_size: BATCH_SIZE) do |batch|
            batch.each do |project|
              migrate_project(project)
            end
          end
        end
      end

      def migrate_project(project)
        if preview?
          puts "Would have migrated project #{project.full_name} (#{project.id})."
        else
          service = ::Ci::JobToken::AutopopulateAllowlistService.new(project, @user)
          service.execute

          puts "Migrated project #{project.full_name} (#{project.id})."
        end
      rescue StandardError => error
        puts "Error migrating project #{project.full_name} (#{project.id}): #{error.message}"
      end

      def project_ids_to_migrate
        Array.wrap(authorization_log_project_ids_with_enforcement_disabled) - Array.wrap(@exclude_ids)
      end

      def valid_configuration?
        @only_ids.nil? || @exclude_ids.nil?
      end

      def preview?
        @preview
      end

      def preview_notice
        notice("PREVIEW MODE ENABLED")
      end

      def configuration_error
        notice("ERROR: ONLY_PROJECT_IDS and EXCLUDE_PROJECT_IDS cannot both be set, try again.")
      end

      def no_project_to_migrate_notice
        notice("No projects found to migrate, exiting.")
      end

      def notice(message)
        puts "##########"
        puts "#"
        puts "# #{message}"
        puts "#"
        puts "##########"
      end

      def parse_project_ids(ids_string)
        return if ids_string.blank?

        ids_string.split(',')
          .map(&:strip)
          .map(&:to_i)
          .uniq
      end

      private

      def authorization_log_project_ids
        return @only_ids if @only_ids.present?

        ::Ci::JobToken::Authorization
          .select("accessed_project_id, COUNT(accessed_project_id) log_size")
          .group(:accessed_project_id)
          .pluck(:accessed_project_id)
      end

      def authorization_log_project_ids_with_enforcement_disabled
        ::ProjectCiCdSetting
          .where(project_id: authorization_log_project_ids)
          .where(inbound_job_token_scope_enabled: false)
          .pluck(:project_id)
      end
    end
  end
end
