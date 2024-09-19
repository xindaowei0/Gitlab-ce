# frozen_string_literal: true

class AddMaxNumberOfVulnerabilitiesToProjectSettings < Gitlab::Database::Migration[2.2]
  milestone '17.5'

  def change
    add_column :project_settings, :max_number_of_vulnerabilities, :integer
  end
end
