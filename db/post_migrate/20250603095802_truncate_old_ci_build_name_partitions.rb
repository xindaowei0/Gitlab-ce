# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class TruncateOldCiBuildNamePartitions < Gitlab::Database::Migration[2.3]
  disable_ddl_transaction!
  milestone '18.1'

  def up
    truncate_tables!('gitlab_partitions_dynamic.ci_build_names_100',
      'gitlab_partitions_dynamic.ci_build_names_101',
      'gitlab_partitions_dynamic.ci_build_names_102')
  end

  def down
    # no-op
  end
end
