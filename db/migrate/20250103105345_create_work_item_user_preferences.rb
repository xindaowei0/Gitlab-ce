# frozen_string_literal: true

class CreateWorkItemUserPreferences < Gitlab::Database::Migration[2.2]
  milestone '17.8'

  UNIQUE_INDEX_NAME = 'uniq_preference_by_user_namespace_and_work_item_type'

  # rubocop:disable Migration/EnsureFactoryForTable -- https://gitlab.com/gitlab-org/gitlab/-/issues/468630
  # the factory exist in spec/factories/work_items/user_preference.rb
  def change
    create_table :work_item_user_preferences do |t|
      t.timestamps_with_timezone null: false

      t.bigint :user_id, null: false, foreign_key: { on_delete: :cascade }
      t.bigint :namespace_id, null: false, foreign_key: { on_delete: :cascade }
      t.bigint :work_item_type_id, null: false, foreign_key: { on_delete: :cascade }
      t.text :sort, limit: 255

      t.index %i[user_id namespace_id work_item_type_id], name: UNIQUE_INDEX_NAME
    end
  end
  # rubocop:enable Migration/EnsureFactoryForTable
end
