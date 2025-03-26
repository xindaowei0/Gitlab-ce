# frozen_string_literal: true

class CreateGroupPushRules < Gitlab::Database::Migration[2.2]
  milestone '17.11'
  disable_ddl_transaction!

  def change
    create_table :group_push_rules do |t|
      t.timestamps_with_timezone null: false

      t.text :commit_message_regex, limit: 255
      t.text :branch_name_regex, limit: 255
      t.text :commit_message_negative_regex, limit: 255
      t.text :author_email_regex, limit: 255
      t.text :file_name_regex, limit: 255

      t.bigint :group_id, null: false

      t.integer :max_file_size, null: false, default: 0

      t.boolean :member_check, null: false, default: false

      t.boolean :prevent_secrets, null: false, default: false
      t.boolean :reject_unsigned_commits
      t.boolean :commit_committer_check
      t.boolean :deny_delete_tag
      t.boolean :reject_non_dco_commits
      t.boolean :commit_committer_name_check, null: false, default: false

      t.index :group_id
    end

    add_check_constraint :group_push_rules, "char_length(author_email_regex::text) <= 511",
      "author_email_regex_size_constraint"
    add_check_constraint :group_push_rules, "char_length(branch_name_regex::text) <= 511",
      "branch_name_regex_size_constraint"
    add_check_constraint :group_push_rules, "char_length(commit_message_negative_regex::text) <= 2047",
      "commit_message_negative_regex_size_constraint"
    add_check_constraint :group_push_rules, "char_length(commit_message_regex::text) <= 511",
      "commit_message_regex_size_constraint"
    add_check_constraint :group_push_rules, "char_length(file_name_regex::text) <= 511",
      "file_name_regex_size_constraint"
  end
end
