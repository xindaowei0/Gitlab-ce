# frozen_string_literal: true

class RemoveRecordsWithoutOrganizationFromOrganizationUsers < Gitlab::Database::Migration[2.2]
  milestone '17.4'

  disable_ddl_transaction!
  restrict_gitlab_migration gitlab_schema: :gitlab_main

  class OrganizationUser < MigrationRecord
    include EachBatch
  end

  def up
    OrganizationUser.where('organization_id NOT IN (SELECT id FROM organizations)').each_batch do |batch|
      batch.delete_all
    end
  end

  def down
    # no-op
  end
end
