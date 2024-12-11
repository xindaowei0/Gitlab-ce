# frozen_string_literal: true

module Ci
  module JobToken
    class AutopopulateAllowlistService
      include ::Gitlab::Loggable

      COMPACTION_LIMIT = Ci::JobToken::ProjectScopeLink::PROJECT_LINK_DIRECTIONAL_LIMIT

      def initialize(project_id)
        @project_id = project_id
      end

      def execute
        ApplicationRecord.transaction do
          compactor.allowlist_groups.each do |target_group|
            Ci::JobToken::GroupScopeLink.create!(
              source_project_id: @project_id,
              target_group: target_group,
              autopopulated: true
            )
          end

          compactor.allowlist_projects.each do |target_project|
            Ci::JobToken::ProjectScopeLink.create!(
              source_project_id: @project_id,
              target_project: target_project,
              direction: :inbound,
              autopopulated: true
            )
          end
        end
      rescue StandardError => error
        logger.error(build_structured_payload(message: error.to_s, project_id: @project_id))
      end

      def logger
        @logger ||= Gitlab::AppJsonLogger.build
      end

      private

      def compactor
        @compactor ||= begin
          compactor = Ci::JobToken::AuthorizationsCompactor.new(@project_id)
          compactor.compact(COMPACTION_LIMIT)
          compactor
        end
      end
    end
  end
end
