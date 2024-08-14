# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    class MigrateIssuesDatesToDatesSources < BatchedMigrationJob
      feature_category feature_category: :team_planning

      def perform
        each_sub_batch do |issues|
          WorkItems::DatesSource.bulk_insert!(
            issues
              .id_not_in(WorkItems::DatesSource.select(:issue_id))
              .select(
                'id as issue_id',
                'namespace_id',
                'start_date',
                'due_date',
                'TRUE as start_date_is_fixed',
                'TRUE as due_date_is_fixed',
                'now() as created_at',
                'now() as updated_at'
              )
          )
        end
      end
    end
  end
end
