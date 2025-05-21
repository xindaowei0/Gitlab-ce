# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    class NoOpUpdate < BatchedMigrationJob
      feature_category :team_planning
      operation_name :no_op_update

      def perform
        each_sub_batch do |sub_batch|
          sub_batch.update_all("#{batch_column} = #{batch_column}")
        end
      end
    end
  end
end
