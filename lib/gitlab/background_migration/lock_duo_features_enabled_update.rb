# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    class LockDuoFeaturesEnabledUpdate < BatchedMigrationJob
      operation_name :lock_duo_features_enabled_update
      scope_to ->(relation) { relation.where(lock_duo_features_enabled: true, duo_features_enabled: true) }
      feature_category :ai_abstraction_layer

      def perform
        each_sub_batch do |sub_batch|
          sub_batch.update_all(lock_duo_features_enabled: false)
        end
      end
    end
  end
end
