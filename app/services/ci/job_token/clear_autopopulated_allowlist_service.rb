# frozen_string_literal: true

module Ci
  module JobToken
    class ClearAutopopulatedAllowlistService
      def initialize(project_id)
        @project_id = project_id
      end

      def execute
        ApplicationRecord.transaction do
          Ci::JobToken::GroupScopeLink.autopopulated.with_source(@project_id).delete_all
          Ci::JobToken::ProjectScopeLink.autopopulated.with_source(@project_id).delete_all
        end
      end
    end
  end
end
