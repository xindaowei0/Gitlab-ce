# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    class BackfillFindingNewUuid < BatchedMigrationJob
      operation_name :backfill_finding_new_uuid
      feature_category :vulnerability_management

      def perform
        each_sub_batch do |sub_batch|
          records_to_update = sub_batch
            .where(new_uuid: nil)
            .where.not(security_project_tracked_context_id: nil)
            .pluck(:id, :report_type, :primary_identifier_fingerprint, :location_fingerprint, :project_id,
              :security_project_tracked_context_id)

          next if records_to_update.empty?

          updates = records_to_update.map do |id, report_type, _primary_fp, _location_fp, project_id, context_id|
            uuid = generate_uuid(
              report_type: report_type,
              primary_identifier_fingerprint: primary_fp,
              location_fingerprint: location_fp,
              project_id: project_id,
              context_id: context_id
            )
            { id: id, new_uuid: uuid }
          end

          connection.execute(build_update_sql(updates))
        end
      end

      private

      def generate_uuid(report_type:, primary_identifier_fingerprint:, location_fingerprint:, project_id:, context_id:)
        components = [report_type, primary_identifier_fingerprint, location_fingerprint, project_id, context_id]
        Gitlab::UUID.v5(components.join('-'))
      end

      def build_update_sql(updates)
        return if updates.empty?

        values = updates.map { |u| "(#{u[:id]}, '#{u[:new_uuid]}')" }.join(', ')

        <<~SQL
          UPDATE vulnerability_occurrences
          SET new_uuid = updates.new_uuid::uuid
          FROM (VALUES #{values}) AS updates(id, new_uuid)
          WHERE vulnerability_occurrences.id = updates.id
        SQL
      end
    end
  end
end
