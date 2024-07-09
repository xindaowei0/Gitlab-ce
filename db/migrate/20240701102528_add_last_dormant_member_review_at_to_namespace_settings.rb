# frozen_string_literal: true

class AddLastDormantMemberReviewAtToNamespaceSettings < Gitlab::Database::Migration[2.2]
  milestone '17.2'

  disable_ddl_transaction!

  def up
    add_column :namespace_settings, :last_dormant_member_review_at, :datetime_with_timezone

    add_concurrent_index(
      :namespace_settings, [:last_dormant_member_review_at, :namespace_id],
      where: 'remove_dormant_members IS true',
      name: 'idx_namespace_settings_on_last_dormant_member_review_at_id'
    )
  end

  def down
    remove_column :namespace_settings, :last_dormant_member_review_at
  end
end
