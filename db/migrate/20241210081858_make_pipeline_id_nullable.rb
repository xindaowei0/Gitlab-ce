# frozen_string_literal: true

class MakePipelineIdNullable < Gitlab::Database::Migration[2.2]
  milestone '17.7'

  def change
    change_column_null :ci_builds, :commit_id, true
  end
end
