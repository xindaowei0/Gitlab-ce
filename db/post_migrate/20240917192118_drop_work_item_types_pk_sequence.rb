# frozen_string_literal: true

class DropWorkItemTypesPkSequence < Gitlab::Database::Migration[2.2]
  milestone '17.5'

  def up
    connection.execute(<<~SQL)
      DROP SEQUENCE IF EXISTS work_item_types_id_seq CASCADE;
    SQL
  end

  def down
    connection.execute(<<~SQL)
      CREATE SEQUENCE work_item_types_id_seq
      START WITH 10000000
      INCREMENT BY 1
      NO MINVALUE
      NO MAXVALUE
      CACHE 1;

      ALTER SEQUENCE work_item_types_id_seq OWNED BY work_item_types.id;

      ALTER TABLE ONLY work_item_types ALTER COLUMN id SET DEFAULT nextval('work_item_types_id_seq'::regclass);
    SQL
  end
end
