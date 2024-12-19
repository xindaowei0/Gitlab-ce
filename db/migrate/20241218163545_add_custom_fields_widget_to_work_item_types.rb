# frozen_string_literal: true

class AddCustomFieldsWidgetToWorkItemTypes < Gitlab::Database::Migration[2.2]
  include Gitlab::Database::MigrationHelpers::WorkItems::Widgets

  restrict_gitlab_migration gitlab_schema: :gitlab_main
  disable_ddl_transaction!
  milestone '17.8'

  WORK_ITEM_TYPE_ENUM_VALUES = [
    0, # issue
    1, # incident
    2, # test_case
    3, # requirement
    4, # task
    5, # objective
    6, # key_result
    7, # epic
    8  # ticket
  ]

  WIDGETS = [
    {
      name: 'Custom fields',
      widget_type: 26
    }
  ]

  def up
    WORK_ITEM_TYPE_ENUM_VALUES.each do |type_enum_value|
      add_widget_definitions(type_enum_value: type_enum_value, widgets: WIDGETS)
    end
  end

  def down
    WORK_ITEM_TYPE_ENUM_VALUES.each do |type_enum_value|
      remove_widget_definitions(type_enum_value: type_enum_value, widgets: WIDGETS)
    end
  end
end
