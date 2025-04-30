# frozen_string_literal: true

class AddTextLimitToExternalControlName < Gitlab::Database::Migration[2.3]
  milestone '18.0'
  disable_ddl_transaction!

  def up
    add_text_limit :compliance_requirements_controls, :external_control_name, 255
  end

  def down
    remove_text_limit :compliance_requirements_controls, :external_control_name
  end
end
