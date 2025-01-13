module Gitlab
  module BackgroundMigration
    class FixAndCreateComplianceStandardsAdherence < CreateComplianceStandardsAdherence

      feature_category :compliance_management
    end
  end
end

::Gitlab::BackgroundMigration::FixAndCreateComplianceStandardsAdherence.prepend_mod
