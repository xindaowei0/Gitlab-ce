# frozen_string_literal: true

class RemoveCustomerRelationContactsForEpicType < Gitlab::Database::Migration[2.3]
  milestone '18.1'
  restrict_gitlab_migration gitlab_schema: :gitlab_main
  disable_ddl_transaction!

  BATCH_SIZE = 1000
  EPIC_WORK_ITEM_TYPE_ID = 8

  def up
    loop do
      # Get batch of contact IDs to delete
      contact_ids = execute(<<-SQL.squish).pluck('contact_id')
        SELECT DISTINCT icrc.contact_id
        FROM issue_customer_relations_contacts icrc
        JOIN issues i ON icrc.issue_id = i.id
        WHERE i.work_item_type_id = #{EPIC_WORK_ITEM_TYPE_ID}
        LIMIT #{BATCH_SIZE}
      SQL

      break if contact_ids.empty?

      # Delete the batch
      execute(<<-SQL.squish)
        DELETE FROM customer_relations_contacts
        WHERE id IN (#{contact_ids.join(',')})
      SQL
    end
  end

  def down
    # no-op
  end
end
