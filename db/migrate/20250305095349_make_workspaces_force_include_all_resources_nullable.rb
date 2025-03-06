# frozen_string_literal: true

class MakeWorkspacesForceIncludeAllResourcesNullable < Gitlab::Database::Migration[2.2]
  milestone '17.10'

  def change
    change_column_null :workspaces, :force_include_all_resources, true
  end
end
