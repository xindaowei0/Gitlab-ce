# frozen_string_literal: true

class AddTagListToCiPendingBuilds < Gitlab::Database::Migration[2.2]
  milestone '17.9'

  def change
    add_column :ci_pending_builds, :tag_list, :text, array: true, default: []
  end
end
