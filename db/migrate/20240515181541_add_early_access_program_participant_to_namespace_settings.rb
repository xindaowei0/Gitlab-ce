# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class AddEarlyAccessProgramParticipantToNamespaceSettings < Gitlab::Database::Migration[2.2]
  milestone '17.1'

  def change
    add_column :namespace_settings, :early_access_program_participant, :boolean, null: false, default: false
  end
end
