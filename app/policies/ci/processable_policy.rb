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
        enable :_interactions_with_job
      end

      rule { can?(:_interactions_with_job) }.policy do
        enable :_actions_that_generate_processing_data
        enable :cancel_build
      end

      rule { can?(:_actions_that_generate_processing_data) }.policy do
        enable :play_job
        # enable :retry_job
        # enable :unschedule_job
        enable :update_build # TODO: remove at the end because it's ambiguous
        enable :update_commit_status # TODO: remove as it's not used directly.
      end

      # Authorizing the user to access to protected entities.
      # There is a "jailbreak" mode to exceptionally bypass the authorization,
      # however, you should NEVER allow it, rather suspect it's a wrong feature/product design.
      rule { ~can?(:jailbreak) & (archived | protected_ref) }.policy do
        # TODO: these 2 permissions are never called at job-level. These may never
        # be prevented.
        prevent :create_build
        prevent :create_commit_status

        prevent :_interactions_with_job
      end

      # TODO: check if this can be removed altogether.
      rule { ~can?(:jailbreak) & protected_ref & ~admin }.policy do
        prevent :update_commit_status
      end

      # We want to block users from creating new processing data. Existing
      # pipelines can be canceled or job erased.
      rule { ~can?(:jailbreak) & archived }.policy do
        prevent :_actions_that_generate_processing_data
      end
    end
  end
end
