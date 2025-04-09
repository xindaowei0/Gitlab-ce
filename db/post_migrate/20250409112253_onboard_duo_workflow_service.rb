# frozen_string_literal: true

class OnboardDuoWorkflowService < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  restrict_gitlab_migration gitlab_schema: :gitlab_main
  milestone '17.11'

  def up
    return unless Gitlab.com?

    organization_id = Organizations::Organization::DEFAULT_ORGANIZATION_ID

    # Use the service to create required resources
    service = Ai::DuoWorkflows::OnboardingService.new(
      current_user: User.admins.first,
      organization: Organizations::Organization.find_by_id(organization_id)
    )
    service.execute
  end

  def down
    # This migration is not reversible, but we can provide a way to block the service account
    return unless Gitlab.com?
    return unless Ai::DuoWorkflow.connected?

    service_account = Ai::Setting.instance.duo_workflow_service_account_user

    # There is no offboarding service, so we need to block the service account manually
    result = Ai::DuoWorkflow.ensure_service_account_blocked!(
      current_user: User.admins.first,
      service_account: service_account
    )

    if result.success?
      say("Service account successfully blocked.")
    else
      say("Failed to block the service account: #{result.message}")
    end
  end
end
