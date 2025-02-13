# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    class BackfillPartitionedUploads < BatchedMigrationJob
      feature_category :database
      operation_name :backfill

      SUB_BATCH_SIZE = 300

      class Upload < ApplicationRecord
        self.table_name = 'uploads_9ba88c4165'
      end

      def perform
        columns = Upload.column_names - %w(organization_id namespace_id project_id)

        each_sub_batch do |sub_batch|
          relation = sub_batch.select(:id, :model_type).limit(SUB_BATCH_SIZE)

          [
            ['abuse_reports', 'AbuseReport', %w()],
            ['achievements', 'Achievements::Achievement', %w(namespace_id)],
            ['ai_vectorizable_files', 'Ai::VectorizableFile', %w(project_id)],
            ['alert_management_alert_metric_images', 'AlertManagement::MetricImage', %w(project_id)],
            ['appearances', 'Appearance', %w()],
            ['bulk_import_export_uploads', 'BulkImports::ExportUpload', %w(group_id project_id), %w(namespace_id project_id)],
            ['dependency_list_export_parts', 'Dependencies::DependencyListExport::Part', %w(organization_id)],
            ['dependency_list_exports', 'Dependencies::DependencyListExport', %w(organization_id group_id project_id), %w(organization_id namespace_id project_id)],
            ['design_management_designs_versions', 'DesignManagement::Action', %w(namespace_id)],
            ['import_export_uploads', 'ImportExportUpload', %w(group_id project_id), %w(namespace_id project_id)],
            ['issuable_metric_images', 'IssuableMetricImage', %w(namespace_id)],
            ['namespaces', 'Namespace', %w(organization_id)],
            ['notes', 'Note', %w(namespace_id)],
            ['organization_details', 'Organizations::OrganizationDetail', %w(organization_id), nil, 'organization_id'],
            # ['project_relation_export_uploads', 'Projects::ImportExport::RelationExportUpload', %w(project_id)],
            ['topics', 'Projects::Topic', %w(organization_id)],
            ['projects', 'Project', %w(namespace_id)],
            ['snippets', 'Snippet', %w(organization_id)],
            ['user_permission_export_uploads', 'UserPermissionExportUpload', %w()],
            ['users', 'User', %w()],
            ['vulnerability_export_parts', 'Vulnerabilities::Export::Part', %w(organization_id)],
            ['vulnerability_exports', 'Vulnerabilities::Export', %w(organization_id)],
            ['vulnerability_remediations', 'Vulnerabilities::Remediation', %w(project_id)]
          ].each do |model_table, model_name, sources, targets, join_key|
            targets ||= sources
            join_key ||= 'id'
            target_columns = (columns + targets).join(', ')
            source_columns = (columns.map { |c| "uploads.#{c}"} + sources.map { |c| "model.#{c}"}).join(', ')
            on_conflict = if targets.any?
                                   "UPDATE SET #{targets.map { |c| "#{c} = EXCLUDED.#{c}" }.join(', ')}"
                                 else
                                   "NOTHING"
                                 end

            update =  <<~SQL
                WITH relation AS MATERIALIZED (#{relation.to_sql}),
                  filtered_relation AS MATERIALIZED (SELECT id FROM relation WHERE model_type = '#{model_name}' LIMIT #{SUB_BATCH_SIZE})
                INSERT INTO uploads_9ba88c4165 (#{target_columns})
                SELECT #{source_columns}
                FROM uploads
                JOIN #{model_table} AS model ON uploads.model_id = model.#{join_key}
                WHERE uploads.id IN (SELECT id FROM filtered_relation)
                ON CONFLICT ON CONSTRAINT uploads_9ba88c4165_pkey DO #{on_conflict};
            SQL
            begin
              connection.execute(update)
            rescue StandardError => e
              puts update
              puts e.message

              raise e
            end
          end
        end
      end
    end
  end
end
