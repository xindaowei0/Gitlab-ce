# frozen_string_literal: true

module ChatMessage
  class DeploymentMessage < BaseMessage

    def attachments
      []
    end

    private

    def message
      'deploy has happened'
    end
  end
end
