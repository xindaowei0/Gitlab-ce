# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class AddColumnDeletionNeedsToBeReviewedToPiplUsers < Gitlab::Database::Migration[2.2]
  milestone '17.10'

  def change
    add_column :pipl_users, :deletion_needs_to_be_reviewed, :boolean, default: false, null: false
  end
end
