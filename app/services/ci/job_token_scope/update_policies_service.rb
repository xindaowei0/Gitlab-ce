# frozen_string_literal: true

module Ci
  module JobTokenScope
    class UpdatePoliciesService < ::BaseService
      include EditScopeValidations

      def execute(target_path, policies)
        return unless Feature.enabled?(:add_policies_to_ci_job_token, project)

        target = find_target_using_path(target_path)

        return error_target_not_found unless target

        validate_permissions!(target)

        link = find_link_using_source_and_target(target)

        return error_link_not_found unless link

        if link.update(job_token_policies: policies)
          ServiceResponse.success(payload: link)
        else
          error_updating(link)
        end

      rescue EditScopeValidations::ValidationError => e
        ServiceResponse.error(message: e.message, reason: :insufficient_permissions)
      end

      private

      def error_target_not_found
        ServiceResponse.error(message: 'The target does not exist', reason: :not_found)
      end

      def error_no_permissions
        ServiceResponse.error(
          message: 'You have insufficient permission to update this job token scope',
          reason: :insufficient_permissions
        )
      end

      def error_link_not_found
        ServiceResponse.error(
          message: 'Unable to find a job token scope with the given project & target',
          reason: :not_found
        )
      end

      def error_updating(link)
        ServiceResponse.error(
          message: link&.errors&.full_messages || 'Failed to update job token scope'
        )
      end

      def validate_permissions!(target)
        if target.is_a?(Group)
          validate_source_project_and_target_group_access!(project, target, current_user)
        elsif target.is_a?(Project)
          validate_source_project_and_target_project_access!(project, target, current_user)
        end
      end

      def find_target_using_path(target_path)
        ::Group.find_by_full_path(target_path) ||
          ::Project.find_by_full_path(target_path)
      end

      def find_link_using_source_and_target(target)
        if target.is_a?(Group)
          Ci::JobToken::GroupScopeLink.for_source_and_target(project, target)
        elsif target.is_a?(Project)
          Ci::JobToken::ProjectScopeLink.with_access_direction(:inbound).for_source_and_target(project, target)
        end
      end
    end
  end
end
