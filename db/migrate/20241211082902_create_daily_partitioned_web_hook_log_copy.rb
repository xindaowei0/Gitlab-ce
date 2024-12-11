# frozen_string_literal: true

class CreateDailyPartitionedWebHookLogCopy < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  milestone '17.7'

  TABLE_NAME = :web_hook_logs_daily
  SOURCE_TABLE_NAME = :web_hook_logs

  def up
    execute(<<~SQL)
      CREATE TABLE #{TABLE_NAME} (
        LIKE #{SOURCE_TABLE_NAME} INCLUDING ALL EXCLUDING INDEXES,
        PRIMARY KEY (id, created_at)
      ) PARTITION BY RANGE (created_at)
    SQL
  end

  def down
    execute(<<~SQL)
      DROP TABLE #{TABLE_NAME}
    SQL
  end
end
