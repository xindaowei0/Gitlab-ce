# frozen_string_literal: true

class UpdateExternalAuditEventDestinationsLimitTo15 < Gitlab::Database::Migration[2.3]
  restrict_gitlab_migration gitlab_schema: :gitlab_main

  milestone '18.1'

  def up
    create_or_update_plan_limit('external_audit_event_destinations', 'default', 15)
    create_or_update_plan_limit('external_audit_event_destinations', 'ultimate', 15)
    create_or_update_plan_limit('external_audit_event_destinations', 'ultimate_trial', 15)
    create_or_update_plan_limit('external_audit_event_destinations', 'ultimate_trial_paid_customer', 15)
    create_or_update_plan_limit('external_audit_event_destinations', 'opensource', 15)
  end

  def down
    # Revert back to default of 5
    create_or_update_plan_limit('external_audit_event_destinations', 'default', 5)
    create_or_update_plan_limit('external_audit_event_destinations', 'ultimate', 5)
    create_or_update_plan_limit('external_audit_event_destinations', 'ultimate_trial', 5)
    create_or_update_plan_limit('external_audit_event_destinations', 'ultimate_trial_paid_customer', 5)
    create_or_update_plan_limit('external_audit_event_destinations', 'opensource', 5)
  end
end
