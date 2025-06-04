# frozen_string_literal: true

class DeleteDataFromTopicsTable < Gitlab::Database::Migration[2.3]
  milestone '18.1'

  restrict_gitlab_migration gitlab_schema: :gitlab_main

  def up
    define_batchable_model('topics').limit(50).delete_all
  end

  def down
    # no-op
  end
end
