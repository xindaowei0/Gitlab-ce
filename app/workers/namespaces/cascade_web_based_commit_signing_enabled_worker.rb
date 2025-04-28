# frozen_string_literal: true

module Namespaces
  class CascadeWebBasedCommitSigningEnabledWorker
    include ApplicationWorker
    extend ActiveSupport::Concern

    feature_category :source_code_management

    idempotent!
    defer_on_database_health_signal :gitlab_main, [:zoekt_repositories], 10.minutes
    deduplicate :until_executed, if_deduplicated: :reschedule_once
    urgency :low
    data_consistency :delayed
    loggable_arguments 0
    worker_resource_boundary :memory

    def perform(*args)
      group_id = args[0]
      group = Group.find_by_id(group_id)
      web_based_commit_signing_enabled = group.namespace_settings.web_based_commit_signing_enabled

      Namespaces::CascadeWebBasedCommitSigningEnabledService.new(
        web_based_commit_signing_enabled).cascade_for_group(group)
    end
  end
end
