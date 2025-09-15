# frozen_string_literal: true

class CreateCellsDeletedClaims < Gitlab::Database::Migration[2.3]
  milestone '18.5'
  disable_ddl_transaction!

  def up
    create_table :cells_deleted_claims, if_not_exists: true do |t| # rubocop:disable Migration/EnsureFactoryForTable -- False positive
      t.timestamps_with_timezone null: false
      t.bigint :deleted_row_identifier, null: false
      t.text :source_table, null: false, limit: 63
      t.jsonb :deleted_row_data, null: false

      t.index [:deleted_row_identifier, :source_table], unique: true,
        name: 'index_deleted_claims_on_deleted_row_id_and_source_table'
    end

    execute <<~SQL
      CREATE OR REPLACE FUNCTION record_claim_deletion()
      RETURNS TRIGGER AS $$
      DECLARE
        v_deleted_row_data JSONB;
        v_deleted_row_identifier BIGINT;
      BEGIN
        v_deleted_row_data := to_jsonb(OLD);

        BEGIN
          v_deleted_row_identifier := OLD.id;
        EXCEPTION WHEN OTHERS THEN
          v_deleted_row_identifier := NULL;
        END;

        IF v_deleted_row_identifier IS NOT NULL THEN
          INSERT INTO cells_deleted_claims (
            deleted_row_identifier,
            source_table,
            deleted_row_data,
            created_at,
            updated_at
          ) VALUES (
            v_deleted_row_identifier,
            TG_TABLE_NAME,
            v_deleted_row_data,
            CURRENT_TIMESTAMP,
            CURRENT_TIMESTAMP
          );
        END IF;

        RETURN OLD;
      END;
      $$ LANGUAGE plpgsql;
    SQL

    execute <<~SQL
      CREATE OR REPLACE TRIGGER gpg_key_subkeys_deletion_audit
      BEFORE DELETE ON gpg_key_subkeys
      FOR EACH ROW
      EXECUTE FUNCTION record_claim_deletion();
    SQL

    execute <<~SQL
      CREATE OR REPLACE TRIGGER emails_deletion_audit
      BEFORE DELETE ON emails
      FOR EACH ROW
      EXECUTE FUNCTION record_claim_deletion();
    SQL
  end

  def down
    execute "DROP TRIGGER IF EXISTS gpg_key_subkeys_deletion_audit ON gpg_key_subkeys;"
    execute "DROP TRIGGER IF EXISTS emails_deletion_audit ON emails;"
    execute "DROP FUNCTION IF EXISTS record_claim_deletion() CASCADE;"
    drop_table :cells_deleted_claims
  end
end
