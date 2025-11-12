# frozen_string_literal: true

module Namespaces
  module Stateful
    extend ActiveSupport::Concern

    STATES = {
      ancestor_inherited: nil,
      archived: 1,
      deletion_scheduled: 2,
      creation_in_progress: 3,
      deletion_in_progress: 4,
      transfer_in_progress: 5,
      maintenance: 6
    }.with_indifferent_access.freeze

    included do
      state_machine :state, initial: :ancestor_inherited do
        state :ancestor_inherited, value: STATES[:ancestor_inherited]
        state :archived, value: STATES[:archived]
        state :deletion_scheduled, value: STATES[:deletion_scheduled]
        state :creation_in_progress, value: STATES[:creation_in_progress]
        state :deletion_in_progress, value: STATES[:deletion_in_progress]
        state :transfer_in_progress, value: STATES[:transfer_in_progress]
        state :maintenance, value: STATES[:maintenance]

        event :start_transfer do
          transition [:ancestor_inherited] => :transfer_in_progress
        end

        event :complete_transfer do
          transition [:transfer_in_progress] => :ancestor_inherited
        end

        before_transition :update_state_metadata
        after_failure :save_state_failure
      end

      def update_state_metadata(transition)
        options = transition.args.first || {}
        current_user = options[:current_user]

        raise ArgumentError, "current_user is required for #{transition.event} transition" unless current_user

        namespace_details.state_metadata.merge!(
          last_updated_at: Time.current,
          last_changed_by_user_id: current_user.id,
          last_error: nil
        )
      end

      def save_state_failure(transition)
        options = transition.args.first || {}
        current_user = options[:current_user]

        error_message = if errors[:state].present?
                          errors[:state].join(', ')
                        else
                          "Unknown transition failure"
                        end

        metadata_update = {
          last_updated_at: Time.current,
          last_error: error_message
        }
        metadata_update[:last_changed_by_user_id] = current_user.id if current_user

        namespace_details.state_metadata.merge!(metadata_update)
        namespace_details.save!
      end
    end
  end
end
