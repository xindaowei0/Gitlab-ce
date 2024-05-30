# frozen_string_literal: true

class RenameModelToPromptTypeForAiFeatureSettings < Gitlab::Database::Migration[2.2]
  milestone '17.1'

  def change
    rename_column :ai_self_hosted_models, :model, :prompt_type
  end
end
