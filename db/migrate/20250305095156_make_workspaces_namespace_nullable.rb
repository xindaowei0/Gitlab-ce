# frozen_string_literal: true

class MakeWorkspacesNamespaceNullable < Gitlab::Database::Migration[2.2]
  milestone '17.10'

  def change
    change_column_null :workspaces, :namespace, true
  end
end
