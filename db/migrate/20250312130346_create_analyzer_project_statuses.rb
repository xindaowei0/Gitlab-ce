# frozen_string_literal: true

class CreateAnalyzerProjectStatuses < Gitlab::Database::Migration[2.2]
  milestone '17.10'

  PROJECT_ID_FK_INDEX_NAME = 'index_analyzer_project_statuses_on_project_id'
  ANALYZER_TYPE_INDEX_NAME = 'index_analyzer_project_statuses_status'
  TRAVERSAL_IDS_INDEX_NAME = 'index_analyzer_project_statuses_gin_traversal_ids'

  def up
    create_table :analyzer_project_statuses do |t|
      t.timestamps_with_timezone null: false
      t.bigint :project_id, null: false, index: { name: PROJECT_ID_FK_INDEX_NAME }
      t.bigint :type, null: false
      t.bigint :status, null: false
      t.bigint :traversal_ids, array: true, default: [], null: false
      t.index :traversal_ids, using: :gin, name: TRAVERSAL_IDS_INDEX_NAME
      t.index [:project_id, :type], unique: true, name: ANALYZER_TYPE_INDEX_NAME
    end
  end

  def down
    drop_table :analyzer_project_statuses
  end
end
