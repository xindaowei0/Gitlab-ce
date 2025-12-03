# frozen_string_literal: true

module Gitlab
  module Security
    class SecurityManagerConfig
      def self.enabled?
        @enabled ||= begin
          env_value = ENV.fetch('GITLAB_SECURITY_MANAGER_ROLE', 'false').downcase
          %w[true 1 yes on enabled].include?(env_value)
        end
      end

      def self.access_level
        enabled? ? 25 : nil
      end
    end
  end
end
