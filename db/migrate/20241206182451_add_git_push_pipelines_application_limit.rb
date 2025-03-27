# frozen_string_literal: true

class AddGitPushPipelinesApplicationLimit < Gitlab::Database::Migration[2.2]
  milestone '17.8'

  def change
    add_column(:application_settings, :git_push_pipeline_limit, :integer, default: 4, null: false)
  end
end
