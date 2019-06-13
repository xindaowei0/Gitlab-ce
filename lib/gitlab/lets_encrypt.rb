# frozen_string_literal: true

module Gitlab
  module LetsEncrypt
    def self.enabled?(domain)
      # check if whole integration is disabled
      return false unless ::Gitlab::LetsEncrypt::Client.new.enabled?

      Feature.enabled?(:pages_auto_ssl_for_project, domain.project)
    end
  end
end
