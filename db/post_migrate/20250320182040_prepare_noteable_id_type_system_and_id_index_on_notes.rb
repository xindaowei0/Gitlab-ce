# frozen_string_literal: true

class PrepareNoteableIdTypeSystemAndIdIndexOnNotes < Gitlab::Database::Migration[2.2]
  milestone '17.11'

  OLD_INDEX_NAME = 'index_notes_on_noteable_id_noteable_type_and_id'
  NEW_INDEX_NAME = 'index_notes_on_noteable_id_noteable_type_system_and_id'

  def up
    # TODO: Index to be created synchronously in https://gitlab.com/gitlab-org/gitlab/-/issues/XXXXX
    prepare_async_index :notes, [:noteable_id, :noteable_type, :system, :id], name: NEW_INDEX_NAME # rubocop:disable Migration/PreventIndexCreation -- replacing an existing index

    # TODO: Index to be destroyed synchronously in https://gitlab.com/gitlab-org/gitlab/-/issues/XXXXX
    prepare_async_index_removal :notes, [:noteable_id, :noteable_type, :id], name: OLD_INDEX_NAME
  end

  def down
    unprepare_async_index :notes, [:noteable_id, :noteable_type, :system, :id], name: NEW_INDEX_NAME

    unprepare_async_index :notes, [:noteable_id, :noteable_type, :id], name: OLD_INDEX_NAME
  end
end
