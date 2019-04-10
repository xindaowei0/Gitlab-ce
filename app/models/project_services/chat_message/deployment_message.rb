# frozen_string_literal: true

module ChatMessage
  class DeploymentMessage < BaseMessage
    def initialize(params)
      super
    end

    def attachments
      []
    end

    def activity
      {
        title: "implement me",
        subtitle: "subtitle",
        text: 'some title'
      }
    end

    private

    def message
      "implement me"
    end
  end
end
