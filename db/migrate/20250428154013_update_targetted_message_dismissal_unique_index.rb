# frozen_string_literal: true

class UpdateTargettedMessageDismissalUniqueIndex < Gitlab::Database::Migration[2.3]
  milestone '18.0'

  disable_ddl_transaction!

  # rubocop:disable Migration/AddIndex, Migration/RemoveIndex -- these are on empty tables
  def up
    remove_index :targeted_message_dismissals, name: 'index_targeted_message_dismissals_on_message_user_in_namespace'

    add_index(
      :targeted_message_dismissals,
      [:user_id, :namespace_id, :targeted_message_id],
      unique: true, name: 'index_targeted_message_dismissals_on_message_user_in_namespace'
    )
  end

  def down
    remove_index :targeted_message_dismissals, name: 'index_targeted_message_dismissals_on_message_user_in_namespace'

    add_index(
      :targeted_message_dismissals,
      [:targeted_message_id, :user_id, :namespace_id],
      unique: true, name: 'index_targeted_message_dismissals_on_message_user_in_namespace'
    )
  end
  # rubocop:enable Migration/AddIndex, Migration/RemoveIndex
end
