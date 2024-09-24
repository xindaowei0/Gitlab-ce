# frozen_string_literal: true

class SetMaxNumberOfVulnerabilitiesPerProjectInApplicationSettingsTable < Gitlab::Database::Migration[2.2]
  restrict_gitlab_migration gitlab_schema: :gitlab_main
  enable_lock_retries!

  milestone '17.5'

  def up
    return unless Gitlab.com?

    execute 'UPDATE application_settings SET max_number_of_vulnerabilities_per_project = 10000'
  end

  def down
    return unless Gitlab.com?

    execute 'UPDATE application_settings SET max_number_of_vulnerabilities_per_project = nil'
  end
end
