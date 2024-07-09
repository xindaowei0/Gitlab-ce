# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    class BackfillNewAuditEventTables < BatchedMigrationJob
      operation_name :migrate_audit_events
      feature_category :audit_events

      def perform
        each_sub_batch do |sub_batch|
          sub_batch_ids = sub_batch.pluck(:id).join(', ')

          insert_project_audit_events(sub_batch_ids)
          insert_group_audit_events(sub_batch_ids)
          insert_user_audit_events(sub_batch_ids)
          insert_instance_audit_events(sub_batch_ids)
        end
      end

      private

      def insert_project_audit_events(sub_batch_ids)
        connection.execute <<~SQL
          INSERT INTO project_audit_events (id, created_at, project_id, author_id, target_id, details, ip_address, author_name, entity_path, target_details, target_type)
          SELECT id, created_at, entity_id, author_id, target_id, details, ip_address, author_name, entity_path, target_details, target_type
          FROM audit_events
          WHERE entity_type = 'Project' AND id IN (#{sub_batch_ids})
          ON CONFLICT (id, created_at) DO NOTHING
        SQL
      end

      def insert_group_audit_events(sub_batch_ids)
        connection.execute <<~SQL
          INSERT INTO group_audit_events (id, created_at, group_id, author_id, target_id, details, ip_address, author_name, entity_path, target_details, target_type)
          SELECT id, created_at, entity_id, author_id, target_id, details, ip_address, author_name, entity_path, target_details, target_type
          FROM audit_events
          WHERE entity_type = 'Group' AND id IN (#{sub_batch_ids})
          ON CONFLICT (id, created_at) DO NOTHING
        SQL
      end

      def insert_user_audit_events(sub_batch_ids)
        connection.execute <<~SQL
          INSERT INTO user_audit_events (id, created_at, user_id, author_id, target_id, details, ip_address, author_name, entity_path, target_details, target_type)
          SELECT id, created_at, entity_id, author_id, target_id, details, ip_address, author_name, entity_path, target_details, target_type
          FROM audit_events
          WHERE entity_type = 'User' AND id IN (#{sub_batch_ids})
          ON CONFLICT (id, created_at) DO NOTHING
        SQL
      end

      def insert_instance_audit_events(sub_batch_ids)
        connection.execute <<~SQL
          INSERT INTO instance_audit_events (id, created_at, author_id, target_id, details, ip_address, author_name, entity_path, target_details, target_type)
          SELECT id, created_at, author_id, target_id, details, ip_address, author_name, entity_path, target_details, target_type
          FROM audit_events
          WHERE entity_type = 'Gitlab::Audit::InstanceScope' AND id IN (#{sub_batch_ids})
          ON CONFLICT (id, created_at) DO NOTHING
        SQL
      end
    end
  end
end
