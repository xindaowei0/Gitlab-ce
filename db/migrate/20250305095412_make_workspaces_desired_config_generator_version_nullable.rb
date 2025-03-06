# frozen_string_literal: true

class MakeWorkspacesDesiredConfigGeneratorVersionNullable < Gitlab::Database::Migration[2.2]
  milestone '17.10'

  def change
    change_column_null :workspaces, :desired_config_generator_version, true
  end
end
