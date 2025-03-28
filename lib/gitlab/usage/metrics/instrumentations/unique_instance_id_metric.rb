# frozen_string_literal: true

module Gitlab
  module Usage
    module Metrics
      module Instrumentations
        class UniqueInstanceIdMetric < GenericMetric
          value do
            Gitlab::GlobalAnonymousId.unique_instance_id
          end
        end
      end
    end
  end
end
