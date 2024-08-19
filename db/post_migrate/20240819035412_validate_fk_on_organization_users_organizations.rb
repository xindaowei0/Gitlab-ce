# frozen_string_literal: true

class ValidateFkOnOrganizationUsersOrganizations < Gitlab::Database::Migration[2.2]
  milestone '17.4'

  def up
    validate_foreign_key :organization_users, :organization_id, name: :fk_8471abad75
  end

  def down
    # no-op
  end
end
