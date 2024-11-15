# frozen_string_literal: true

class FailImmediately < Gitlab::Database::Migration[2.2]

  milestone '17.6'

  def up
    raise "Explode"
  end

  def down
    # NOP
  end
end
