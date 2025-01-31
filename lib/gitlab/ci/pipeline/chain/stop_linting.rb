# frozen_string_literal: true

module Gitlab
  module Ci
    module Pipeline
      module Chain
        # During linting, we don't want to persist the pipeline and skip
        # all the other steps that operate on a persisted context.
        # This causes the chain to break at this point.
        class StopLinting < Chain::Base
          def perform!
            # no-op
          end

          def break?
            @command.linting?
          end
        end
      end
    end
  end
end
