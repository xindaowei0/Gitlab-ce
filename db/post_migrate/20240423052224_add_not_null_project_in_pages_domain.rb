# frozen_string_literal: true

class AddNotNullProjectInPagesDomain < Gitlab::Database::Migration[2.2]
  milestone '17.1'

  def up
    change_column_null :pages_domains, :project_id, false
  end

  def down
    change_column_null :pages_domains, :project_id, true
  end
end
