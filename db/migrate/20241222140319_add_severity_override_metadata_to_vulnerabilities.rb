# frozen_string_literal: true

class AddSeverityOverrideMetadataToVulnerabilities < Gitlab::Database::Migration[2.2]
  milestone '17.8'

  def up
    add_column :vulnerabilities, :severity_override_metadata, :jsonb, null: false, default: {}
  end

  def down
    remove_column :vulnerabilities, :severity_override_metadata
  end
end
