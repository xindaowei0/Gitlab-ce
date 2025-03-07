# frozen_string_literal: true

class AddMetadataFieldToNonSqlServicePing < Gitlab::Database::Migration[2.2]
  milestone '17.10'

  def change
    add_column(:non_sql_service_pings, :metadata, :jsonb, nullable: true, default: {})
  end
end
