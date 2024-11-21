# frozen_string_literal: true

module Environments
  class RecalculateAutoStopService
    attr_reader :deployable, :environment

    def initialize(deployable)
      @deployable = deployable
      @environment = deployable.persisted_environment
    end

    def execute
      return unless deployable.prepares_environment? || deployable.accesses_environment?
      return unless environment.present?

      auto_stop_in = deployable.expanded_auto_stop_in || last_successful_deployable&.expanded_auto_stop_in

      environment.update!(auto_stop_in: auto_stop_in) if auto_stop_in.present?
    end

    private

    def last_successful_deployable
      environment.last_deployment&.deployable
    end
  end
end
