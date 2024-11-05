# frozen_string_literal: true

class AddSoftwareLicenseSpdxIdentifierToSoftwareLicensePolicies < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  milestone '17.6'

  def up
    add_column :software_license_policies,
      :software_license_spdx_identifier,
      :text,
      null: true,
      if_not_exists: true
    add_text_limit :software_license_policies, :software_license_spdx_identifier, 255
  end

  def down
    remove_column :software_license_policies, :software_license_spdx_identifier, if_exists: true
  end
end
