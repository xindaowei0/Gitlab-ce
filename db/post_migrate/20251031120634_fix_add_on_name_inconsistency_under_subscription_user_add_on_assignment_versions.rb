# frozen_string_literal: true

class FixAddOnNameInconsistencyUnderSubscriptionUserAddOnAssignmentVersions < Gitlab::Database::Migration[2.3]
  milestone '18.6'
  disable_ddl_transaction!

  restrict_gitlab_migration gitlab_schema: :gitlab_main

  def up
    # Update numeric add_on_name values to their string equivalents
    # Mapping based on GitlabSubscriptions::AddOn enum:
    # 1 => code_suggestions, 2 => product_analytics, 3 => duo_enterprise
    # 4 => duo_amazon_q, 5 => duo_core, 6 => duo_self_hosted
    mapping = {
      '1' => 'code_suggestions',
      '2' => 'product_analytics',
      '3' => 'duo_enterprise',
      '4' => 'duo_amazon_q',
      '5' => 'duo_core',
      '6' => 'duo_self_hosted'
    }

    mapping.each do |numeric_value, string_value|
      update_column_in_batches(:subscription_user_add_on_assignment_versions, :add_on_name,
        string_value, batch_size: 500) do |table, query|
        query.where(table[:add_on_name].eq(numeric_value))
      end
    end
  end

  def down
    # no-op
  end
end
