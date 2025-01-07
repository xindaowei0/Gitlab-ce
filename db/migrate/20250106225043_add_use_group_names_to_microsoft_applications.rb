# frozen_string_literal: true

class AddUseGroupNamesToMicrosoftApplications < Gitlab::Database::Migration[2.2]
  milestone '17.9'

  def change
    add_column :system_access_microsoft_applications, :use_group_names, :boolean, default: false, null: false
    add_column :system_access_group_microsoft_applications, :use_group_names, :boolean, default: false, null: false
    add_column :system_access_instance_microsoft_applications, :use_group_names, :boolean, default: false, null: false
  end
end
