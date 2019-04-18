# frozen_string_literal: true

module ChatMessage
  class DeploymentMessage < BaseMessage
    attr_reader :deployable_id
    attr_reader :deployable_url
    attr_reader :environment
    attr_reader :short_sha
    attr_reader :commit_url

    def initialize(data)
      super

      @deployable_id = data[:deployable_id]
      @status = data[:status]
      @deployable_url = data[:deployable_url]
      @environment = data[:environment]
      @short_sha = data[:short_sha]
      @commit_url = data[:commit_url]
    end

    def attachments
      [{
        text: "#{project_link}: Deploy to #{environment} #{status}\n#{deployment_link}, SHA #{commit_link}, by #{user_combined_name}",
        color: color
      }]
    end

    private

    def color
      case @status
      when 'success'
        'good'
      when 'canceled'
        'warning'
      when 'failed'
        'danger'
      end
    end

    def message
      "Deploy to #{environment} #{status} (#{deployment_link})"
    end

    def commit_link
      link(short_sha, commit_url)
    end

    def project_link
      link(project_name, project_url)
    end

    def deployment_link
      link("Job ##{deployable_id}", deployable_url)
    end

    def status
      @status == 'success' ? 'succeeded' : @status
    end
  end
end
