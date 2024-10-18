# frozen_string_literal: true

module Gitlab
  module InternalEvents
    module Types
      class EarlyAccessProgram < SimpleDelegator
        def track
          return unless user && send_early_access_event?(user)
          return unless namespace && namespace.namespace_settings&.early_access_program_participant?

          ::EarlyAccessProgram::TrackingEvent.create(
            user: user,
            event_name: event_name,
            event_label: properties[:label],
            category: category
          )
        end

        def send_early_access_event?(user)
          Feature.enabled?(:early_access_program, user, type: :wip)
        end
      end
    end
  end
end
