# frozen_string_literal: true

# For fedramp requirements any action performed by an admin
# or group owner must be audited and hence this module
# can be included at service level in case auditing is required
module ComplianceManagement
  module FedrampAuditEventUtility
    extend ActiveSupport::Concern

    def create_audit_event(action, author, scope, message, _additional_details = {})
      ::Gitlab::Audit::Auditor.audit({
        name: action,
        author: author,
        scope: scope,
        message: message,
        target: self,
        additional_details: additional_details
      })
    end
  end
end
