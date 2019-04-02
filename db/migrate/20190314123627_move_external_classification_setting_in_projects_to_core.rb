# frozen_string_literal: true

class MoveExternalClassificationSettingInProjectsToCore < ActiveRecord::Migration[5.0]
  DOWNTIME = false

  def up
    unless column_exists?(:projects,
                          :external_authorization_classification_label)
      add_column :projects,
                 :external_authorization_classification_label,
                 :string
    end
  end

  def down
    if column_exists?(:projects,
                      :external_authorization_classification_label)
      remove_column :projects,
                    :external_authorization_classification_label,
                    :string
    end
  end
end
