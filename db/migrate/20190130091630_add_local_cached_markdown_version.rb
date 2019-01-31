# frozen_string_literal: true

class AddLocalCachedMarkdownVersion < ActiveRecord::Migration[5.0]
  include Gitlab::Database::MigrationHelpers

  DOWNTIME = false

  def change
    add_column :abuse_reports, :cached_markdown_version_hash, :bigint
    add_column :appearances, :cached_markdown_version_hash, :bigint
    add_column :application_setting_terms, :cached_markdown_version_hash, :bigint
    add_column :broadcast_messages, :cached_markdown_version_hash, :bigint
    add_column :epics, :cached_markdown_version_hash, :bigint
    add_column :issues, :cached_markdown_version_hash, :bigint
    add_column :labels, :cached_markdown_version_hash, :bigint
    add_column :merge_requests, :cached_markdown_version_hash, :bigint
    add_column :milestones, :cached_markdown_version_hash, :bigint
    add_column :namespaces, :cached_markdown_version_hash, :bigint
    add_column :notes, :cached_markdown_version_hash, :bigint
    add_column :projects, :cached_markdown_version_hash, :bigint
    add_column :releases, :cached_markdown_version_hash, :bigint
    add_column :resource_label_events, :cached_markdown_version_hash, :bigint
    add_column :snippets, :cached_markdown_version_hash, :bigint
    add_column :user_statuses, :cached_markdown_version_hash, :bigint
    add_column :application_settings, :cached_markdown_version_hash, :bigint
    add_column :application_settings, :local_markdown_version, :integer, default: 0, null: false
  end
end
