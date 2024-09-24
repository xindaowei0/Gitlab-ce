# frozen_string_literal: true

class AddModelIdentifierToAiSelfHostedModels < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!

  milestone '17.5'

  def up
    with_lock_retries do
      add_column :ai_self_hosted_models, :model_identifier, :text, null: true, if_not_exists: true
    end

    add_text_limit :ai_self_hosted_models, :model_identifier, 255
  end

  def down
    with_lock_retries do
      remove_column :ai_self_hosted_models, :model_identifier, if_exists: true
    end
  end
end
