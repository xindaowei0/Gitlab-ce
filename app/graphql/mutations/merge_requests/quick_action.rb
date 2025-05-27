# frozen_string_literal: true

module Mutations
  module MergeRequests
    class QuickAction < BaseMutation
      graphql_name 'MergeRequestQuickAction'

      argument :action, GraphQL::Types::String, required: true,
        description: 'Quick action to execute.'
      argument :iid, GraphQL::Types::String, required: true,
        description: 'Internal ID of the merge request.'
      argument :project_path, GraphQL::Types::ID, required: true,
        description: 'Full path of the project.'

      field :errors, [GraphQL::Types::String], null: false,
        description: 'Errors encountered during action execution.'
      field :merge_request, Types::MergeRequestType, null: true,
        description: 'Updated merge request after action execution.'

      def resolve(project_path:, iid:, action:)
        start_time = Time.current

        log_info(
          message: 'QuickAction mutation called',
          project_path: project_path,
          iid: iid,
          action: action
        )

        # Validate inputs
        return validation_error('Project path cannot be empty') if project_path.blank?
        return validation_error('IID cannot be empty') if iid.blank?
        return validation_error('Action cannot be empty') if action.blank?
        return validation_error("Unknown action: #{action}") unless valid_action?(action)

        project = Project.find_by_full_path(project_path)
        unless project
          log_error(message: 'Project not found', project_path: project_path)
          return error_response("Project not found")
        end

        merge_request = project.merge_requests.find_by_iid(iid)
        unless merge_request
          log_error(message: 'Merge request not found', iid: iid)
          return error_response("Merge request not found")
        end

        log_info(
          message: 'Found merge request',
          merge_request_id: merge_request.id,
          current_state: merge_request.state
        )

        # Check permissions using GitLab's official logic
        unless can_execute_action?(merge_request, action)
          log_error(
            message: 'Permission denied',
            user: current_user&.username,
            action: action,
            merge_request_id: merge_request.id
          )
          return error_response("You don't have permission to perform this action")
        end

        # Execute the action with proper error handling
        result = execute_action(merge_request, action, project)

        duration = ((Time.current - start_time) * 1000).round(2)
        log_info(
          message: 'QuickAction completed',
          action: action,
          duration_ms: duration
        )

        result

      rescue StandardError => e
        duration = ((Time.current - start_time) * 1000).round(2) if start_time
        log_error(
          message: 'Error in QuickAction mutation',
          error: e.message,
          duration_ms: duration
        )

        error_response("Error: #{e.message}")
      end

      private

      def log_info(message:, **params)
        Gitlab::AppLogger.info(
          message: message,
          class: self.class.name,
          **params
        )
      end

      def log_error(message:, **params)
        Gitlab::AppLogger.error(
          message: message,
          class: self.class.name,
          **params
        )
      end

      def valid_action?(action)
        %w[rebase approve unapprove].include?(action)
      end

      def validation_error(message)
        { merge_request: nil, errors: [message] }
      end

      def error_response(message)
        { merge_request: nil, errors: [message] }
      end

      def success_response(merge_request)
        { merge_request: merge_request, errors: [] }
      end

      def execute_action(merge_request, action, project)
        case action
        when 'rebase'
          execute_rebase_action(merge_request, project)
        when 'approve'
          execute_approve_action(merge_request, project)
        when 'unapprove'
          execute_unapprove_action(merge_request, project)
        else
          error_response("Unknown action: #{action}")
        end
      end

      def execute_rebase_action(merge_request, project)
        log_info(
          message: 'Attempting to rebase merge request',
          merge_request_id: merge_request.id
        )

        # Refresh the merge request to avoid stale object errors
        merge_request.reset

        # Use GitLab's official rebase validation logic
        unless can_rebase?(merge_request)
          error_message = get_rebase_error_message(merge_request)
          log_error(
            message: 'Rebase validation failed',
            error: error_message,
            merge_request_id: merge_request.id
          )
          return error_response(error_message)
        end

        # Try to use the rebase service instead of direct worker call
        begin
          log_info(message: 'Attempting rebase via service')

          result = ::MergeRequests::RebaseService.new(
            project: project,
            current_user: current_user
          ).execute(merge_request)

          if result[:status] == :success
            log_info(
              message: 'Rebase initiated successfully',
              merge_request_id: merge_request.id
            )
            merge_request.reset
            success_response(merge_request)
          else
            error_message = result[:message] || "Failed to initiate rebase"
            log_error(
              message: 'Rebase service failed',
              error: error_message,
              merge_request_id: merge_request.id
            )
            error_response(error_message)
          end

        rescue StandardError => e
          log_error(
            message: 'Rebase service failed with exception',
            error: e.message,
            merge_request_id: merge_request.id
          )

          # Fallback: Try using the UpdateService approach
          fallback_rebase_with_service(merge_request, project, e)
        end
      end

      def fallback_rebase_with_service(merge_request, project, original_error)
        log_info(message: 'Trying UpdateService approach as fallback')
        merge_request.reset

        result = ::MergeRequests::UpdateService.new(
          project: project,
          current_user: current_user,
          params: { rebase: true }
        ).execute(merge_request)

        if result[:status] == :success
          log_info(
            message: 'Rebase initiated successfully via UpdateService',
            merge_request_id: merge_request.id
          )
          merge_request.reset
          success_response(merge_request)
        else
          error_message = result[:message] || "Failed to initiate rebase via UpdateService"
          log_error(
            message: 'UpdateService rebase failed',
            error: error_message,
            merge_request_id: merge_request.id
          )
          error_response(error_message)
        end

      rescue StandardError => fallback_error
        log_error(
          message: 'UpdateService fallback also failed',
          error: fallback_error.message,
          merge_request_id: merge_request.id
        )
        error_response("Failed to start rebase: #{original_error.message}")
      end

      def execute_approve_action(merge_request, project)
        log_info(
          message: 'Attempting to approve merge request',
          merge_request_id: merge_request.id
        )

        merge_request.reset

        return error_response("Cannot approve this merge request") unless can_approve?(merge_request)

        begin
          success = ::MergeRequests::ApprovalService.new(
            project: project,
            current_user: current_user
          ).execute(merge_request)

          unless success
            log_error(
              message: 'Approval service returned false',
              merge_request_id: merge_request.id
            )
            return error_response("Failed to approve merge request")
          end

          log_info(
            message: 'Merge request approved successfully',
            merge_request_id: merge_request.id
          )
          merge_request.reset
          success_response(merge_request)

        rescue StandardError => e
          log_error(
            message: 'Approval failed',
            error: e.message,
            merge_request_id: merge_request.id
          )
          error_response("Failed to approve: #{e.message}")
        end
      end

      def execute_unapprove_action(merge_request, project)
        log_info(
          message: 'Attempting to unapprove merge request',
          merge_request_id: merge_request.id
        )

        merge_request.reset

        return error_response("Cannot unapprove this merge request") unless can_unapprove?(merge_request)

        begin
          success = ::MergeRequests::RemoveApprovalService.new(
            project: project,
            current_user: current_user
          ).execute(merge_request)

          unless success
            log_error(
              message: 'Unapproval service returned false',
              merge_request_id: merge_request.id
            )
            return error_response("Failed to unapprove merge request")
          end

          log_info(
            message: 'Merge request unapproved successfully',
            merge_request_id: merge_request.id
          )
          merge_request.reset
          success_response(merge_request)

        rescue StandardError => e
          log_error(
            message: 'Unapproval failed',
            error: e.message,
            merge_request_id: merge_request.id
          )
          error_response("Failed to unapprove: #{e.message}")
        end
      end

      def can_execute_action?(merge_request, action)
        case action
        when 'rebase'
          can_rebase?(merge_request)
        when 'approve'
          can_approve?(merge_request)
        when 'unapprove'
          can_unapprove?(merge_request)
        else
          false
        end
      end

      # Replicate GitLab's official rebase condition logic
      def can_rebase?(merge_request)
        return false unless merge_request.open?
        return false unless merge_request.source_branch_exists?
        return false if merge_request.rebase_in_progress?

        # Use GitLab's official permission check pattern
        access_check = ::Gitlab::UserAccess.new(current_user, container: merge_request.source_project)
        access_check.can_push_to_branch?(merge_request.source_branch)
      end

      # Get the appropriate rebase error message using GitLab's logic
      def get_rebase_error_message(merge_request)
        return "Merge request is not open" unless merge_request.open?
        return "Source branch does not exist" unless merge_request.source_branch_exists?
        return "A rebase is already in progress" if merge_request.rebase_in_progress?

        if merge_request.respond_to?(:permits_force_push?) && !merge_request.permits_force_push?
          return "This merge request branch is protected from force push"
        end

        if merge_request.respond_to?(:cannot_be_merged?) && merge_request.cannot_be_merged?
          return "This merge request is currently in an unmergeable state, and cannot be rebased"
        end

        "Cannot rebase this merge request"
      end

      # Replicate GitLab's official approval condition logic
      def can_approve?(merge_request)
        return false unless merge_request.persisted?
        return false if merge_request.merged?
        return false unless merge_request.open?

        # Check if user is eligible for approval
        merge_request.eligible_for_approval_by?(current_user)
      end

      # Replicate GitLab's official unapproval condition logic
      def can_unapprove?(merge_request)
        return false unless merge_request.persisted?
        return false if merge_request.merged?
        return false unless merge_request.open?

        # Check if user is eligible for unapproval
        merge_request.eligible_for_unapproval_by?(current_user)
      end
    end
  end
end
