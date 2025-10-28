# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class MigrationInstanceVariableValueLength < Gitlab::Database::Migration[2.3]
  milestone '18.6'

  disable_ddl_transaction!

  def up
    # Remove the existing constraint
    remove_check_constraint :ci_instance_variables, :check_956afd70f1

    # The encrypted size is the actual length + 16 bytes for AES-GCM overhead,
    # plus 1/3 for base encoding:
    #     (10_000 + 16) / 3 * 4 with a bit of padding => 13_579
    #     (5_000_000 + 16) / 3 * 4  with a bit of padding => 6_777_800
    # using debugger to get the actual length of encrypted value is the
    # simplest way to get the value.
    add_check_constraint :ci_instance_variables,
      '((variable_type = 2) AND (char_length(encrypted_value) <= 67800))
                         OR (char_length(encrypted_value) <= 13579)',
      :check_956afd70f1
  end

  def down
    # Remove the conditional constraint
    remove_check_constraint :ci_instance_variables, :check_956afd70f1

    # Restore the original constraint
    add_check_constraint :ci_instance_variables,
      'char_length(encrypted_value) <= 13579',
      :check_956afd70f1
  end
end
