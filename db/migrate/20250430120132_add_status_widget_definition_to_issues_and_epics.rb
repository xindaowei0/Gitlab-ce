# frozen_string_literal: true

class AddStatusWidgetDefinitionToIssuesAndEpics < Gitlab::Database::Migration[2.3]
  include Gitlab::Database::MigrationHelpers::WorkItems::Widgets

  restrict_gitlab_migration gitlab_schema: :gitlab_main
  disable_ddl_transaction!
  milestone '18.0'

  WORK_ITEM_TYPE_ENUM_VALUES = [0, 7] # issues, epics
  WIDGETS = [
    {
      name: 'Status',
      widget_type: 26
    }
  ]

  def up
    add_widget_definitions(type_enum_value: WORK_ITEM_TYPE_ENUM_VALUES, widgets: WIDGETS)
  end

  def down
    remove_widget_definitions(type_enum_value: WORK_ITEM_TYPE_ENUM_VALUES, widgets: WIDGETS)
  end
end
