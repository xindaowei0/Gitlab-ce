# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class PopulateCveInPmAdvisories < Gitlab::Database::Migration[2.2]
  milestone '17.8'

  disable_ddl_transaction!

  restrict_gitlab_migration gitlab_schema: :gitlab_main

  BATCH_SIZE = 1000

  def up
    advisory_model = Class.new(ActiveRecord::Base) do
      self.table_name = 'pm_advisories'
      include EachBatch
    end

    advisory_model.each_batch(of: BATCH_SIZE) do |batch|
      batch.each do |advisory|
        cve = extract_cve_from_identifiers(advisory.identifiers)
        advisory.update_column(:cve, cve) if cve
      end
    end
  end

  def down
    # no-op
  end

  private

  def extract_cve_from_identifiers(identifiers)
    return unless identifiers.is_a?(Array)

    cve_identifier = identifiers.find { |identifier| identifier['type']&.downcase == 'cve' }
    cve_identifier['name'] if cve_identifier
  end
end
