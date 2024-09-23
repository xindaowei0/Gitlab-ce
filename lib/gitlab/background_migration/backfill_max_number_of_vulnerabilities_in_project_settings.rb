# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    # Background migration to set the 'max_number_of_vulnerabilities' in the 'project_settings' table.
    class BackfillMaxNumberOfVulnerabilitiesInProjectSettings < BatchedMigrationJob
      feature_category :vulnerability_management

      def perform; end
    end
  end
end
Gitlab::BackgroundMigration::BackfillMaxNumberOfVulnerabilitiesInProjectSettings.prepend_mod
