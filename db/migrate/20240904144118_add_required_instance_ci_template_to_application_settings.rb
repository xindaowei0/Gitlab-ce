# frozen_string_literal: true

class AddRequiredInstanceCiTemplateToApplicationSettings < Gitlab::Database::Migration[2.2]
  milestone '17.3'

  # rubocop:disable Migration/PreventStrings -- Reverting changes done in https://gitlab.com/gitlab-org/gitlab/-/merge_requests/161992
  def change
    add_column :application_settings, :required_instance_ci_template, :string
  end
  # rubocop:enable Migration/PreventStrings
end
