# frozen_string_literal: true

class BackfillDeploymentApprovalData < Gitlab::Database::Migration[2.2]
  milestone '17.0'
  restrict_gitlab_migration gitlab_schema: :gitlab_main
  disable_ddl_transaction!

  BATCH_SIZE = 500

  def up
    protected_environments_model = define_batchable_model('protected_environments')

    protected_environments_model.each_batch(of: BATCH_SIZE) do |_relation|
      connection.execute(
        <<~SQL
          INSERT INTO protected_environment_approval_rules
                      (protected_environment_id,
                       created_at,
                       updated_at,
                       access_level,
                       required_approvals)
          SELECT id,
                 Now(),
                 Now(),
                 30,
                 required_approval_count
          FROM   protected_environments
          WHERE  required_approval_count > 0
                 AND NOT EXISTS (SELECT 1
                                 FROM   protected_environment_approval_rules
                                 WHERE  protected_environment_id =
                                        protected_environments.id)
        SQL
      )
    end
  end

  def down
    # noop
  end
end
