# frozen_string_literal: true

class AddSoftwareLicenseExistenceConstraintToSoftwareLicensePolicies < Gitlab::Database::Migration[2.2]
  milestone '17.1'
  disable_ddl_transaction!

  CHECK_LICENSE_CONSTRAINT = 'software_license_policies_license_or_custom_license_existence'

  def up
    add_check_constraint(:software_license_policies,
      '(((software_license_id IS NULL) <> (custom_software_license_id IS NULL)))',
      CHECK_LICENSE_CONSTRAINT)
  end

  def down
    remove_check_constraint :software_license_policies, CHECK_LICENSE_CONSTRAINT
  end
end
