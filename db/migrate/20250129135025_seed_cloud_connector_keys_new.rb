# frozen_string_literal: true

class SeedCloudConnectorKeysNew < Gitlab::Database::Migration[2.2]
  milestone '17.9'
  restrict_gitlab_migration gitlab_schema: :gitlab_main

  def change
    # no-op due to https://gitlab.com/gitlab-org/gitlab/-/issues/527923
  end
end
