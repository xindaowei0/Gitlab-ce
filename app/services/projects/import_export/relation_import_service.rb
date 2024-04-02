# frozen_string_literal: true

# Imports a selected relation into an existing project, skipping any identified
# duplicates. Duplicates are matched on the `iid` of the record being imported.
module Projects
  module ImportExport
    class RelationImportService
      include ::Services::ReturnServiceResponses

      # Creates a new RelationImportService.
      #
      # @param [User] current_user
      # @param [Hash] params
      def initialize(current_user, params:)
        @current_user = current_user
        @params = params.dup
      end

      # Checks the validity of the chosen project and triggers the re-import of
      # the chosen relation.
      #
      # @return [Services::ServiceResponse]
      def execute
        return error('404 Not Found', :not_found) unless project
        return error('403 Forbidden', :forbidden) unless user_permitted?
        return error('409 Conflict', :conflict) if import_in_progress?
        return error('422 Unprocessable Content', :unprocessable_entity) unless upload_valid?

        tracker = create_status_tracker

        attach_import_file(params[:file])

        Projects::ImportExport::RelationImportWorker.perform_async(
          tracker.id,
          current_user.id
        )

        success(tracker)
      rescue StandardError => e
        error(e.message, :bad_request)
      end

      private

      attr_reader :current_user, :params, :strategy

      def user_permitted?
        Ability.allowed?(current_user, :admin_project, project)
      end

      def attach_import_file(file)
        project.update(import_export_upload: ImportExportUpload.new(import_file: file))
      end

      def create_status_tracker
        project.relation_import_trackers.create(
          relation: relation
        )
      end

      def relation
        params[:relation]
      end

      def project
        @project ||= Project.find_by_full_path(params[:path])
      end

      def import_in_progress?
        previous_tracker = project.relation_import_trackers.last

        previous_tracker.present? && previous_tracker.started?
      end

      def upload_valid?
        return false unless params[:file].content_type.in?(%w[application/gzip application/octet-stream])
        return false if file_size_limit > 0 && params[:file].size > file_size_limit

        true
      end

      def file_size_limit
        @file_size_limit ||= Gitlab::CurrentSettings.current_application_settings.max_import_remote_file_size.megabytes
      end
    end
  end
end
