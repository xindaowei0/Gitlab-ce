# frozen_string_literal: true

class ChangeAllowRunnerRegistrationDefaultOnNamespaceSettingsForGitlabCom < Gitlab::Database::Migration[2.2]
  milestone '17.0'

  def up
    return unless should_run?

    change_column_default :namespace_settings, :allow_runner_registration_token, from: true, to: false
  end

  def down
    return unless should_run?

    change_column_default :namespace_settings, :allow_runner_registration_token, from: false, to: true
  end

  private

  def should_run?
    ::Gitlab.com?
  end
end
