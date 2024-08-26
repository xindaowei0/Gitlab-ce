# frozen_string_literal: true

class AddTextLimitModelDescription < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!

  milestone '17.4'

  def up
    add_text_limit :ml_models, :description, 10_000, validate: false
    add_text_limit :ml_model_versions, :description, 10_000, validate: false
  end

  def down
    remove_text_limit :ml_models, :description
    remove_text_limit :ml_model_versions, :description
  end
end
