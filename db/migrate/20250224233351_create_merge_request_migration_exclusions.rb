# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class CreateMergeRequestMigrationExclusions < Gitlab::Database::Migration[2.2]
  milestone '17.10'

  def change
    create_table :merge_request_migration_exclusions do |t| # rubocop:disable Migration/EnsureFactoryForTable -- https://gitlab.com/gitlab-org/gitlab/-/issues/517248
      t.bigint :merge_request_id, null: false, default: nil
    end
  end
end
