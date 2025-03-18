# frozen_string_literal: true

class AddMergeRequestTitleRegexToProjectSettings < Gitlab::Database::Migration[2.2]
  milestone '17.11'
  enable_lock_retries!

  def up
    # rubocop:disable Migration/AddLimitToTextColumns -- Added in 20241205113743
    add_column :project_settings, :merge_request_title_regex, :text, null: true
    # rubocop:enable Migration/AddLimitToTextColumns
  end

  def down
    remove_column :project_settings, :merge_request_title_regex, :text
  end
end
