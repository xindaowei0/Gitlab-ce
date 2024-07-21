# frozen_string_literal: true

module Notes
  module AbuseReport
    class CreateService < ::Notes::CreateService
      def initialize(user = nil, params = {})
        @current_user = user
        @params = params.dup
      end

      private

      def build_note(executing_user)
        Notes::AbuseReport::BuildService.new(current_user, params).execute
      end

      def after_commit(note)
        note.run_after_commit do
          # Finish the harder work in the background
          # NewNoteWorker.perform_async(note.id)
        end
      end

      def quick_actions_supported?(note)
        false
      end

      def check_for_spam?(_only_commands)
        false
      end

      def when_saved(note, _additional_params)
        # todo_service.new_note(note, current_user)
        # increment_usage_counter(note)
        # track_event(note, current_user)
      end
    end
  end
end
