# frozen_string_literal: true

class CreateAiCodeSuggestionEvents < Gitlab::Database::Migration[2.2]
  include Gitlab::Database::PartitioningMigrationHelpers

  disable_ddl_transaction!
  milestone '17.4'

  def up
    # rubocop:disable Migration/Datetime -- "timestamp" is a column name
    create_table :ai_code_suggestion_events, # rubocop:disable Migration/EnsureFactoryForTable -- code_suggestion_event
      options: 'PARTITION BY RANGE (timestamp)',
      primary_key: [:id, :timestamp] do |t|
      t.bigserial :id, null: false
      t.bigint :user_id, null: false
      t.integer :event, null: false, limit: 2
      t.datetime_with_timezone :timestamp, null: false
      t.text :namespace_path, limit: 255
      t.text :unique_tracking_id, limit: 255
      t.text :language, limit: 255
      t.bigint :suggestion_size, default: 0
      t.timestamps_with_timezone null: false
    end

    create_daterange_partitions(:ai_code_suggestion_events, :timestamp, Date.today, Date.today + 4.months)
    # rubocop:enable Migration/Datetime
  end

  def down
    drop_table :ai_code_suggestion_events
  end
end
