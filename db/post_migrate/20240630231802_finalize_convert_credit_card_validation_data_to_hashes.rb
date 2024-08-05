# frozen_string_literal: true

class FinalizeConvertCreditCardValidationDataToHashes < Gitlab::Database::Migration[2.2]
  milestone '17.2'

  disable_ddl_transaction!

  restrict_gitlab_migration gitlab_schema: :gitlab_main

  def up
    # no-op

    # Removed due to https://gitlab.com/gitlab-org/gitlab/-/issues/473713
  end

  def down
    # no-op
  end
end
