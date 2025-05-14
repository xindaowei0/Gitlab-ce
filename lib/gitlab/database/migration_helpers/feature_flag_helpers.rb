# frozen_string_literal: true

module Gitlab
  module Database
    module MigrationHelpers
      module FeatureFlagHelpers
        def feature_flag_enabled?(feature_flag_name)
          feature_flag_matches_value?(feature_flag_name, 'true')
        end

        def feature_flag_disabled?(feature_flag_name)
          feature_flag_matches_value?(feature_flag_name, 'false')
        end

        def feature_flag_state(feature_flag_name)
          return true if feature_flag_enabled?(feature_flag_name)
          return false if feature_flag_disabled?(feature_flag_name)

          nil
        end

        private

        def feature_flag_matches_value?(feature_flag_name, expected_value)
          feature_gates = DynamicModelHelpers.define_batchable_model('feature_gates',
            connection: ActiveRecord::Base.connection) # rubocop:disable Database/MultipleDatabases -- Flipper models do not inherit from ApplicationRecord
          feature_gates.where(feature_key: feature_flag_name, value: expected_value).exists?
        end
      end
    end
  end
end
