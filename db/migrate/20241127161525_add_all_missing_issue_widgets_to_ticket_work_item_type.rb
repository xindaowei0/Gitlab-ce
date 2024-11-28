# frozen_string_literal: true

class AddAllMissingIssueWidgetsToTicketWorkItemType < Gitlab::Database::Migration[2.2]
  restrict_gitlab_migration gitlab_schema: :gitlab_main
  disable_ddl_transaction!
  milestone '17.7'

  WORK_ITEM_TYPE_ID = 9
  WIDGETS = [
    {
      name: 'Designs',
      widget_type: 22
    },
    {
      name: 'Development',
      widget_type: 23
    }
  ]

  class WidgetDefinition < MigrationRecord
    self.table_name = 'work_item_widget_definitions'
  end

  def up
    definitions = WIDGETS.map { |widget| widget.merge(work_item_type_id: WORK_ITEM_TYPE_ID) }

    WidgetDefinition.upsert_all(
      definitions,
      on_duplicate: :skip
    )
  end

  def down
    WidgetDefinition.where(
      work_item_type_id: WORK_ITEM_TYPE_ID,
      widget_type: WIDGETS.pluck(:widget_type) # rubocop:disable Rails/PluckInWhere -- not ActiveRecord
    ).delete_all
  end
end
