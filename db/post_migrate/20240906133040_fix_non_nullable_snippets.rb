# frozen_string_literal: true

class FixNonNullableSnippets < Gitlab::Database::Migration[2.2]
  milestone '17.4'

  restrict_gitlab_migration gitlab_schema: :gitlab_main
  disable_ddl_transaction!

  def up
    relation = define_batchable_model(:snippets)
      .where(type: 'ProjectSnippet')
      .where.not(organization_id: nil)

    relation.each_batch(of: 1) do |batch|
      batch.update_all(organization_id: nil)
    end
  end

  def down
    # no-op
  end
end
