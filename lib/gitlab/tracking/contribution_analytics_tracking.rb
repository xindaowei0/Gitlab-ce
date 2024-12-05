# frozen_string_literal: true

module Gitlab
  module Tracking
    class ContributionAnalyticsTracking
      def track_event(event_name, **kwargs)
        return unless event_name == 'performed_wiki_action'

        author = kwargs[:user]
        action = kwargs[:additional_properties][:label]
        meta = kwargs[:meta]
        fingerprint = kwargs[:fingerprint]

        WikiPages::EventCreateService.new(author).execute(meta, author, action, fingerprint)
      end
    end
  end
end
