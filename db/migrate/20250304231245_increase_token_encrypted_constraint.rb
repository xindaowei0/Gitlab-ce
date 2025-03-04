# frozen_string_literal: true

class IncreaseTokenEncryptedConstraint < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  milestone '17.10'

  TABLE_NAME = 'ci_runners_e59bb2812d'

  def up
    update_constraint_length(TABLE_NAME, 512)
  end

  def down
    update_constraint_length(TABLE_NAME, 128)
  end

  private

  def update_constraint_length(table_name, length)
    constraint_name = constraint_for_column(table_name)

    unless constraint_name
      warn "No token_encrypted constraint found for table #{TABLE_NAME}"
      return
    end

    # Drop the existing constraint
    execute("ALTER TABLE #{table_name} DROP CONSTRAINT #{constraint_name};")

    # Add the new constraint with 512 character limit
    # rubocop:disable Layout/LineLength -- This is more readable on one line
    execute("ALTER TABLE #{table_name} ADD CONSTRAINT #{constraint_name} CHECK ((char_length(token_encrypted) <= #{length}));")
    # rubocop:enable Layout/LineLength
  end

  def constraint_for_column(table_name)
    # Find the constraint name via SQL; don't assume we know the constraint name
    sql = <<~SQL
      SELECT constraint_name
      FROM information_schema.constraint_column_usage
      WHERE table_name = '#{table_name}'
        AND column_name = 'token_encrypted'
        AND constraint_name LIKE 'check_%';
    SQL

    result = execute(sql).first

    return unless result.present?

    result['constraint_name']
  end
end
