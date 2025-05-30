# frozen_string_literal: true

class AddIndexToComplianceViolationUserMentions < Gitlab::Database::Migration[2.3]
  disable_ddl_transaction!
  milestone '18.1'

  PROJECT_ID_INDEX_NAME = 'idx_compliance_violation_user_mentions_on_project_id'
  NOTE_ID_INDEX_NAME = 'idx_compliance_violation_user_mentions_on_note_id'

  def up
    add_concurrent_index :compliance_violation_user_mentions, :project_id, name: PROJECT_ID_INDEX_NAME
    add_concurrent_index :compliance_violation_user_mentions, :note_id, name: NOTE_ID_INDEX_NAME
  end

  def down
    remove_concurrent_index_by_name :compliance_violation_user_mentions, NOTE_ID_INDEX_NAME
    remove_concurrent_index_by_name :compliance_violation_user_mentions, PROJECT_ID_INDEX_NAME
  end
end
