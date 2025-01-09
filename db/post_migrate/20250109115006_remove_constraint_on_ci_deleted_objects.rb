# frozen_string_literal: true

class RemoveConstraintOnCiDeletedObjects < Gitlab::Database::Migration[2.2]
  milestone '17.8'

  disable_ddl_transaction!

  TABLE_NAME = :ci_deleted_objects
  COLUMN_NAME = :project_id

  def up
    return if constraint_already_valid?

    remove_not_null_constraint(TABLE_NAME, COLUMN_NAME)
  end

  def down
    add_not_null_constraint(TABLE_NAME, COLUMN_NAME, validate: false)
  end

  private

  def constraint_already_valid?
    check_sql = <<~SQL
      SELECT COUNT(*)
      FROM pg_catalog.pg_constraint con
        INNER JOIN pg_catalog.pg_class rel
          ON rel.oid = con.conrelid
        INNER JOIN pg_catalog.pg_namespace nsp
          ON nsp.oid = con.connamespace
      WHERE con.contype = 'c'
      AND con.conname = #{connection.quote(constraint_name)}
      AND nsp.nspname = #{connection.quote(connection.current_schema)}
      AND rel.relname = #{connection.quote(TABLE_NAME)}
      AND con.convalidated = 't'
    SQL

    connection.select_value(check_sql.squish) > 0
  end

  def constraint_name
    not_null_constraint_name(TABLE_NAME, COLUMN_NAME)
  end
end
