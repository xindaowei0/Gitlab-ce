# frozen_string_literal: true

module Gitlab
  module Database
    module LoadBalancing
      module Worker
        def load_balancing_enabled?(worker_class)
          worker_class &&
            worker_class.include?(::WorkerAttributes) &&
            worker_class.utilizes_load_balancing_capabilities? &&
            worker_class.get_data_consistency_feature_flag_enabled?
        end
      end
    end
  end
end
