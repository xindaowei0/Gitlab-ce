# frozen_string_literal: true

class AddResourcesWidgetToWorkItemTypes < Gitlab::Database::Migration[2.2]
  class WorkItemType < MigrationRecord
    self.table_name = 'work_item_types'
  end

  class WidgetDefinition < MigrationRecord
    self.table_name = 'work_item_widget_definitions'
  end

  restrict_gitlab_migration gitlab_schema: :gitlab_main
  disable_ddl_transaction!
  milestone '17.7'

  WIDGET_NAME = 'Resources'
  WIDGET_ENUM_VALUE = 26
  WORK_ITEM_TYPES = %w[
    Issue
    Task
    Incident
  ].freeze

  def up
    widgets = WorkItemType.where(name: WORK_ITEM_TYPES).map do |type|
      { work_item_type_id: type.id, name: WIDGET_NAME, widget_type: WIDGET_ENUM_VALUE }
    end

    return if widgets.empty?

    # We might have installations that already received this migration.
    # Using upsert would update their records, but we can also skip it.
    WidgetDefinition.upsert_all(
      widgets,
      on_duplicate: :skip
    )
  end

  def down
    WidgetDefinition.where(widget_type: WIDGET_ENUM_VALUE).delete_all
  end
end
