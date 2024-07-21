# frozen_string_literal: true

module Notes
  module AbuseReport
    class BuildService < ::Notes::BuildService
      def initialize(user = nil, params = {})
        @current_user = user
        @params = params.dup
      end

      private

      def handle_external_author

      end

      def handle_confidentiality_params

      end

      def new_note(params, discussion)
        AntiAbuse::Reports::Note.new(params.merge(author: current_user))
      end

      def find_discussion(discussion_id)
        AntiAbuse::Reports::Note.find_discussion(discussion_id)
      end

      def discussion_not_found
        note = AntiAbuse::Reports::Note.new
        note.errors.add(:base, _('Discussion to reply to cannot be found'))
        note
      end
    end
  end
end
