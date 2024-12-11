# frozen_string_literal: true

module Ci
  class RunScheduledBuildService
    def initialize(build)
      @build = build
    end

    def execute
      ::Gitlab::Auth::Identity.with_composite_identity(primary_user: build.user, scoped_user: build.scoped_user) do
        raise Gitlab::Access::AccessDeniedError unless Ability.allowed?(build.user, :update_build, build)

        build.enqueue_scheduled!
      end
    end

    attr_reader :build
  end
end
