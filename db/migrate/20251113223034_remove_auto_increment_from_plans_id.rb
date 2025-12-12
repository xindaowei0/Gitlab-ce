# frozen_string_literal: true

class RemoveAutoIncrementFromPlansId < Gitlab::Database::Migration[2.3]
  milestone '18.8'

  def up
    change_column_default :plans, :id, nil
  end

  def down
    change_column_default :plans, :id, -> { "nextval('plans_id_seq'::regclass)" }
  end
end
