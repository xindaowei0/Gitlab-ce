# frozen_string_literal: true

module Gitlab
  module Ci
    module Status
      class WaitingForRunnerAck < Status::Core
        def text
          s_('CiStatusText|Waiting')
        end

        def label
          s_('CiStatusLabel|waiting for runner acknowledgment')
        end

        def icon
          'status_pending'
        end

        def favicon
          'favicon_status_pending'
        end

        def name
          'WAITING_FOR_RUNNER_ACK'
        end

        def group
          'waiting-for-runner-ack'
        end

        def details_path
          nil
        end
      end
    end
  end
end
