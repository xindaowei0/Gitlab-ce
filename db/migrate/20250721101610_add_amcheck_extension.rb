# frozen_string_literal: true

class AddAmcheckExtension < Gitlab::Database::Migration[2.3]
  milestone '18.3'

  def up
    create_extension 'amcheck'
  rescue ActiveRecord::StatementInvalid
    # Catch and do not raise error in order to not block gitlab upgrade.
    # Extensive logging for create extension error and solution is done in the create_extension helper method itself.
    # See: https://gitlab.com/gitlab-org/gitlab/-/merge_requests/198071#note_2641708296
    true
  end

  def down
    drop_extension 'amcheck'
  rescue ActiveRecord::StatementInvalid
    # Catch and do not raise error in order to not block gitlab upgrade.
    # Extensive logging for create extension error and solution is done in the create_extension helper method itself.
    # See: https://gitlab.com/gitlab-org/gitlab/-/merge_requests/198071#note_2641708296
    true
  end
end
