# frozen_string_literal: true

module RapidDiffs
  class CommitAppComponent < ViewComponent::Base
    attr_reader :presenter

    delegate :discussions_endpoint, :user_permissions, to: :presenter

    def initialize(presenter)
      @presenter = presenter
    end

    protected

    def extra_app_data
      {
        user_permissions: user_permissions,
        discussions_endpoint: discussions_endpoint
      }
    end

    def extra_prefetch_endpoints
      [discussions_endpoint]
    end
  end
end
