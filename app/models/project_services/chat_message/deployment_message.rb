# frozen_string_literal: true

module ChatMessage
  class DeploymentMessage < BaseMessage
    attr_reader :deployable_id
    attr_reader :deployable_url
    attr_reader :environment

    def initialize(data)
      super

      @deployable_id = data[:deployable_id]
      @status = data[:status]
      @deployable_url = data[:deployable_url]
      @environment = data[:environment]
    end

    def attachments
      []
    end

    private

    def message
      "Deploy to #{environment} #{status} (#{deployment_link})"
    end

    def deployment_link
      link("Job ##{deployable_id}", deployable_url)
    end

    def status
      @status == 'success' ? 'succeeded' : @status
    end
  end
end
