# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class DropMergeRequestDiffLlmSummaryTable < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  milestone '16.11'

  def up
    drop_table :merge_request_diff_llm_summaries, if_exists: true
  end

  def down
    return if table_exists?(:merge_request_diff_llm_summaries)

    create_table :merge_request_diff_llm_summaries do |t|
      t.references :user, null: true, index: true
      t.references :review, null: false, index: true
      t.references :merge_request_diff, null: false
      t.timestamps_with_timezone null: false
      t.integer :provider, null: false, limit: 2
      t.text :content, null: false, limit: 2056
    end
  end
end
