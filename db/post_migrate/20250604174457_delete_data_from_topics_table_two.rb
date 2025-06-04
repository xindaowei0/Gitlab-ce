# frozen_string_literal: true

class DeleteDataFromTopicsTableTwo < Gitlab::Database::Migration[2.3]
  milestone '18.1'

  restrict_gitlab_migration gitlab_schema: :gitlab_main

  def up
    define_batchable_model('topics').where('id < 5978').each_batch(of: 1000) do |batch|
      batch.delete_all
    end
  end

  def down
    # no-op
  end
end
