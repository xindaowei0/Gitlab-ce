# frozen_string_literal: true

module Gitlab
  module Ci
    module Status
      module Build
        class WaitingForRunnerAck < Status::Extended
          def self.matches?(build, _user)
            build.waiting_for_runner_ack?
          end

          def illustration
            {
              image: 'illustrations/empty-state/empty-job-pending-md.svg',
              size: '',
              title: _('This job is waiting for runner confirmation'),
              content: _(
                'This job has been assigned to a runner and is waiting for confirmation that the runner has accepted it'
              )
            }
          end
        end
      end
    end
  end
end
