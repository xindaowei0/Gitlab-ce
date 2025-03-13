# frozen_string_literal: true

class AddJobLiveTraceEnabledToProjectCiCdSettings < Gitlab::Database::Migration[2.2]
  milestone '17.10'

  def change
    add_column :project_ci_cd_settings, :job_live_trace_enabled,
      :boolean, default: false, null: false
  end
end
