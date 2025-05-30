# frozen_string_literal: true

class CreateComplianceViolationUserMentions < Gitlab::Database::Migration[2.3]
  milestone '18.1'

  def change
    create_table :compliance_violation_user_mentions do |t| # rubocop:disable Migration/EnsureFactoryForTable -- No factory needed
      t.bigint :project_compliance_violation_id, null: false
      t.bigint :note_id, null: false
      t.bigint :project_id, null: false
      t.bigint :mentioned_users_ids, array: true, default: nil
      t.bigint :mentioned_projects_ids, array: true, default: nil
      t.bigint :mentioned_groups_ids, array: true, default: nil

      # Add unique index to prevent duplicate user mentions for the same note
      t.index [:project_compliance_violation_id, :note_id],
        unique: true,
        name: 'index_compliance_violation_user_mentions_on_violation_and_note'
    end
  end
end
