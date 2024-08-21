# frozen_string_literal: true

class MakeSlugNonNullableInTopics < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!

  milestone '17.4'

  def up
    change_column_null :topics, :slug, false
  end

  def down
    change_column_null :topics, :slug, true
  end
end
