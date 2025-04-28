# frozen_string_literal: true

class RemoveSoftwareLicenseConstraintFromSoftwareLicensePolicies < Gitlab::Database::Migration[2.2]
  milestone '18.0'
  disable_ddl_transaction!

  def up
    remove_multi_column_not_null_constraint(:software_license_policies,
      :software_license_id,
      :custom_software_license_id)
  end

  def down
    add_multi_column_not_null_constraint(:software_license_policies,
      :software_license_id,
      :custom_software_license_id,
      operator: '>',
      limit: 0)
  end
end
