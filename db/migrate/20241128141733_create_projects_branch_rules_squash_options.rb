# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class CreateProjectsBranchRulesSquashOptions < Gitlab::Database::Migration[2.2]
  milestone '17.7'

  INDEX_NAME = 'index_branch_rule_squash_options_on_protected_branch_id'

  def change
    create_table :projects_branch_rules_squash_options do |t| # rubocop:disable Migration/EnsureFactoryForTable -- See https://gitlab.com/gitlab-org/gitlab/-/merge_requests/174192
      t.belongs_to :protected_branch, foreign_key: true, index: { name: INDEX_NAME }
      t.column :squash_option, :smallint, default: 3, null: false

      t.timestamps_with_timezone null: false
    end
  end
end
