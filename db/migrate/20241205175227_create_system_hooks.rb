# frozen_string_literal: true

class CreateSystemHooks < Gitlab::Database::Migration[2.2]
  milestone '17.7'

  def up
    create_table :system_hooks do |t|
      t.references :projects
      t.string :type, index: true # rubocop:disable Migration/PreventStrings -- Needs to match web_hooks table
      t.boolean :push_events, default: true, null: false
      t.boolean :issues_events, default: false, null: false
      t.boolean :merge_requests_events, default: false, null: false
      t.boolean :tag_push_events, default: false
      t.references :namespaces, column_name: :group_id
      t.boolean :note_events, default: false, null: false
      t.boolean :enable_ssl_verification, default: true
      t.boolean :wiki_page_events, default: false, null: false
      t.boolean :pipeline_events, default: false, null: false
      t.boolean :confidential_issues_events, default: false, null: false
      t.boolean :repository_update_events, default: false, null: false
      t.boolean :job_events, default: false, null: false
      t.boolean :confidential_note_events
      t.text :push_events_branch_filter # rubocop:disable Migration/AddLimitToTextColumns -- Needs to match web_hooks table
      t.string :encrypted_token # rubocop:disable Migration/PreventStrings -- Needs to match web_hooks table  varying
      t.string :encrypted_token_iv # rubocop:disable Migration/PreventStrings -- Needs to match web_hooks table  varying
      t.string :encrypted_url # rubocop:disable Migration/PreventStrings -- Needs to match web_hooks table  varying
      t.string :encrypted_url_iv # rubocop:disable Migration/PreventStrings -- Needs to match web_hooks table  varying
      t.boolean :deployment_events, default: false, null: false
      t.boolean :releases_events, default: false, null: false
      t.boolean :feature_flag_events, default: false, null: false
      t.boolean :member_events, default: false, null: false
      t.boolean :subgroup_events, default: false, null: false
      t.integer :recent_failures, limit: 2, default: 0, null: false
      t.integer :backoff_count, limit: 2, default: 0, null: false
      t.datetime_with_timezone :disabled_until
      t.binary :encrypted_url_variables
      t.binary :encrypted_url_variables_iv
      t.references :integrations, foreign_key: true
      t.integer :branch_filter_strategy, limit: 2, default: 0, null: false
      t.boolean :emoji_events, default: false, null: false
      t.text :name, limit: 255
      t.text :description, limit: 2048
      t.text :custom_webhook_template, limit: 4096
      t.boolean :resource_access_token_events, default: false, null: false
      t.binary :encrypted_custom_headers
      t.binary :encrypted_custom_headers_iv
      t.boolean :project_events, default: false, null: false
      t.boolean :vulnerability_events, default: false, null: false
      t.timestamps null: true # rubocop:disable Migration/Timestamps -- Needs to match web_hooks table
    end
  end

  def down
    drop_table :system_hooks
  end
end
