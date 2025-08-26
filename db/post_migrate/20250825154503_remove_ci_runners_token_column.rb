# frozen_string_literal: true

class RemoveCiRunnersTokenColumn < Gitlab::Database::Migration[2.3]
  include Gitlab::Database::PartitioningMigrationHelpers

  disable_ddl_transaction!

  milestone '18.4'

  def up
    remove_column :ci_runners, :token, if_exists: true
  end

  def down
    add_column :ci_runners, :token, :text, if_not_exists: true

    add_check_constraint(:ci_runners, 'char_length(token) <= 128', 'ci_runners_token_max_length', validate: false)
    add_concurrent_partitioned_index(
      :ci_runners,
      [:token, :runner_type],
      name: 'idx_uniq_ci_runners_on_token_and_type_where_not_null',
      unique: true,
      where: 'token IS NOT NULL')
  end
end
