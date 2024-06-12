# frozen_string_literal: true

class PopulateWorkItemTypeDefinitions < Gitlab::Database::Migration[2.2]
  milestone '17.1'
  restrict_gitlab_migration gitlab_schema: :gitlab_main

  class WorkItemTypeDefinition < MigrationRecord
    self.table_name = 'work_item_type_definitions'
  end

  WORK_ITEM_TYPE_ATTRIBUTES = [
    { id: 1, base_type: 0, name: "Issue", description: nil, icon_name: "issue-type-issue" },
    { id: 2, base_type: 1, name: "Incident", description: nil, icon_name: "issue-type-incident" },
    { id: 3, base_type: 2, name: "Test Case", description: nil, icon_name: "issue-type-test-case" },
    { id: 4, base_type: 3, name: "Requirement", description: nil, icon_name: "issue-type-requirements" },
    { id: 5, base_type: 4, name: "Task", description: nil, icon_name: "issue-type-task" },
    { id: 6, base_type: 5, name: "Objective", description: nil, icon_name: "issue-type-objective" },
    { id: 7, base_type: 6, name: "Key Result", description: nil, icon_name: "issue-type-keyresult" },
    { id: 8, base_type: 7, name: "Epic", description: nil, icon_name: "issue-type-epic" },
    { id: 9, base_type: 8, name: "Ticket", description: nil, icon_name: "issue-type-issue" }
  ]

  def up
    WorkItemTypeDefinition.upsert_all(WORK_ITEM_TYPE_ATTRIBUTES, unique_by: :id, on_duplicate: :do_nothing)
  end

  def down
    WorkItemTypeDefinition.delete_all
  end
end
