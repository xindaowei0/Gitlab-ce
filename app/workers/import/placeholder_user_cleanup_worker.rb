# frozen_string_literal: true

module Import
  class PlaceholderUserCleanupWorker
    include ApplicationWorker

    data_consistency :sticky
    idempotent!
    queue_namespace :cronjob
    feature_category :importers
    sidekiq_options retry: 3

    def perform
      Import::PlaceholderUserAttribute.marked_for_deletion.find_each do |attribute|
        Import::DeletePlaceholderUserWorker
        .perform_async(attribute.placeholder_user_id, { type: 'placeholder_user' })

        attribute.update(
          deletion_attempts: attribute.deletion_attempts + 1,
          last_deletion_attempt_at: Time.current
        )
      end
    end
  end
end
