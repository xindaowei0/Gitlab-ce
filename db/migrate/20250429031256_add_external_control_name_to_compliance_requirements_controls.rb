# frozen_string_literal: true

class AddExternalControlNameToComplianceRequirementsControls < Gitlab::Database::Migration[2.3]
  milestone '18.0'

  # rubocop:disable Migration/AddLimitToTextColumns -- limit is added in a separate migration 20250429032310
  def up
    add_column :compliance_requirements_controls, :external_control_name, :text, null: true
  end
  # rubocop:enable Migration/AddLimitToTextColumns

  def down
    remove_column :compliance_requirements_controls, :external_control_name if external_control_name_exists?
  end

  private

  def external_control_name_exists?
    column_exists?(:compliance_requirements_controls, :external_control_name)
  end
end
