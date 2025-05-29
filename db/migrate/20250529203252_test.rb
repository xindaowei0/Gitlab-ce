# frozen_string_literal: true

class Test < Gitlab::Database::Migration[2.3]
  milestone '18.1'

  def up
    connection.execute(<<~SQL)
      SELECT "Hello world! Goin' up!"
    SQL
  end

  def down
    connection.execute(<<~SQL)
      SELECT "Hello world! Goin' down!"
    SQL
  end
end
