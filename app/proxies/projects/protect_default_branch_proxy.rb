# frozen_string_literal: true

module Projects
  class ProtectDefaultBranchProxy < BaseProxy
    def call
      Projects::ProtectDefaultBranchService
        .new(project)
        .execute
    end
  end
end
