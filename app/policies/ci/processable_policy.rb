# frozen_string_literal: true

module Ci
  module ProcessablePolicy
    extend ActiveSupport::Concern

    included do
      delegate(:project) { @subject.project }

      condition(:archived, scope: :subject) do
        @subject.archived?(log: true)
      end

      condition(:branch_allows_collaboration) do
        @subject.project.branch_allows_collaboration?(@user, @subject.ref)
      end

      rule { can?(:_ci_developer_access) | (can?(:public_access) & branch_allows_collaboration) }.policy do
        enable :_interact_with_job
      end

      rule { can?(:_interact_with_job) }.policy do
        enable :play_job
        # enable :retry_job
        # enable :unschedule_job
        # enable :manage_job_artifacts
        enable :cancel_build
        enable :update_build
        enable :update_commit_status
      end

      rule { can?(:_interact_with_job) & archived }.policy do
        prevent :play_job
        # prevent :retry_job
      end
    end
  end
end
