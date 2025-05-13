# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    # This migration backfills the work_item_current_statuses table with custom statuses based on issue state.
    #
    # For each issue that:
    # - Has state_id: 1 (opened)
    # - Has work_item_type_id: 1 or 5 (issue or task)
    #
    # It does the following:
    # 1. Determines the root namespace ID from namespaces.traversal_ids (first element)
    # 2. Ensures that work_item_custom_statuses exist for all root namespaces in a single batch operation:
    #    - If they don't exist, creates copies of system-defined statuses using batch insert
    #    - Maps system_defined_status_id to custom_status_id for each namespace
    # 3. For all work items across all namespaces in batched operations:
    #    - Uses batch upsert for new records in work_item_current_statuses
    #    - Groups updates by custom_status_id to reduce the number of update_all operations
    #
    # The migration ensures idempotence and performance by:
    # - Using batch operations (insert_all, upsert_all) to minimize database round trips
    # - Implementing fallback strategies for error handling on batch operations
    # - Using unique constraints and conditional updates to prevent duplicate records
    # - Grouping updates by custom_status_id to minimize update_all calls
    class BackfillCustomWorkItemsStatusData < BatchedMigrationJob
      include Gitlab::Utils::StrongMemoize

      operation_name :backfill_custom_work_items_status_data
      feature_category :team_planning

      # These are defined in WorkItems::Type::BASE_TYPES
      ISSUE_WORK_ITEM_TYPE_ID = 1
      TASK_WORK_ITEM_TYPE_ID = 5

      # This is used to filter open issues
      OPEN_STATE_ID = 1

      # Default system status ID for open issues (To do)
      DEFAULT_SYSTEM_STATUS_ID = 1

      # Models used by the migration
      class Issue < ApplicationRecord
        self.table_name = 'issues'
        belongs_to :namespace
      end

      class Namespace < ApplicationRecord
        self.table_name = 'namespaces'
      end

      class WorkItemCurrentStatus < ApplicationRecord
        self.table_name = 'work_item_current_statuses'
      end

      class WorkItemCustomStatus < ApplicationRecord
        self.table_name = 'work_item_custom_statuses'
      end

      # System defined statuses defined in ee/app/models/work_items/statuses/system_defined/status.rb
      # Each system-defined status has:
      # - id: The system-defined ID
      # - name: The display name
      # - color: The color code for the status
      # - category: The category enum value (1=to_do, 2=in_progress, 3=done, 4=cancelled)
      # - position (optional): Sorting position within category
      SYSTEM_DEFINED_STATUSES = [
        { id: 1, name: 'To do', color: '#737278', category: 1 }, # to_do
        { id: 2, name: 'In progress', color: '#1f75cb', category: 2 }, # in_progress
        { id: 3, name: 'Done', color: '#108548', category: 3 }, # done
        { id: 4, name: "Won't do", color: '#DD2B0E', category: 4 }, # cancelled
        { id: 5, name: 'Duplicate', color: '#DD2B0E', category: 4, position: 10 } # cancelled
      ].freeze

      def perform
        each_sub_batch do |relation|
          # Filter only open issues and tasks
          open_issues_and_tasks = relation.where(
            work_item_type_id: [ISSUE_WORK_ITEM_TYPE_ID, TASK_WORK_ITEM_TYPE_ID],
            state_id: OPEN_STATE_ID
          )

          # Skip processing if no matching records in this batch
          next if open_issues_and_tasks.empty?

          # Process open issues with custom statuses
          process_issues(open_issues_and_tasks)
        end
      rescue StandardError => e
        # Log errors but don't fail the migration
        Gitlab::AppLogger.error(
          message: "Error in BackfillCustomWorkItemsStatusData",
          error: e.message,
          backtrace: e.backtrace.join("\n"),
          migration: self.class.name
        )
        raise # Re-raise to trigger retry mechanism
      end

      private

      # Process the collected issues and update their status records
      #
      # @param [ActiveRecord::Relation] issues The issues to process
      def process_issues(issues)
        # Collect issues with their namespace data, particularly root_namespace_id
        issues_with_data = collect_issues_with_namespace_data(issues)
        return if issues_with_data.empty?

        # Group issues by root_namespace_id for more efficient processing
        # This allows us to create custom statuses for each root namespace just once
        issues_by_root_namespace = issues_with_data.group_by { |data| data[:root_namespace_id] }

        # Get all unique root namespace IDs
        root_namespace_ids = issues_by_root_namespace.keys

        # Ensure custom statuses exist for all root namespaces at once
        custom_statuses_by_namespace = ensure_custom_statuses_exist_for_all(root_namespace_ids)

        # Update all work item current statuses in a single batch operation
        update_all_work_item_current_statuses(issues_by_root_namespace, custom_statuses_by_namespace)
      end

      # Collect issues with their namespace data, particularly root_namespace_id
      #
      # @param [ActiveRecord::Relation] issues The issues to process
      # @return [Array<Hash>] Array of issue data hashes with id, namespace_id, and root_namespace_id
      def collect_issues_with_namespace_data(issues)
        issues_with_data = []

        # Eager load namespaces to reduce database queries
        issues.includes(:namespace).find_each do |issue|
          # First element in traversal_ids is the root namespace ID
          root_namespace_id = issue.namespace.traversal_ids.first

          issues_with_data << {
            id: issue.id,
            namespace_id: issue.namespace_id,
            root_namespace_id: root_namespace_id
          }
        end

        issues_with_data
      end

      # Ensure custom statuses exist for all the given root namespaces at once
      # Creates missing statuses using batch operations and returns a mapping from
      # root_namespace_id to a map of system_defined_status_id to custom_status_id
      #
      # @param [Array<Integer>] root_namespace_ids Array of root namespace IDs
      # @return [Hash] Mapping from root_namespace_id to a system_defined_status_id=>custom_status_id map
      def ensure_custom_statuses_exist_for_all(root_namespace_ids)
        return {} if root_namespace_ids.empty?

        # Get all existing custom statuses for the namespaces
        existing_statuses = WorkItemCustomStatus.where(namespace_id: root_namespace_ids)

        # Group existing statuses by namespace_id
        existing_by_namespace = existing_statuses.group_by(&:namespace_id)

        # Prepare records for insertion
        records_to_insert = []
        time_now = Time.current

        # For each root namespace, determine which statuses need to be created
        status_maps_by_namespace = {}

        root_namespace_ids.each do |root_namespace_id|
          # Initialize status map for this namespace
          status_maps_by_namespace[root_namespace_id] = {}

          # Get existing statuses for this namespace
          namespace_statuses = existing_by_namespace[root_namespace_id] || []

          # Get existing status names for case-insensitive comparison
          existing_status_names = namespace_statuses.map { |s| s.name.downcase }

          # Identify missing statuses to create
          SYSTEM_DEFINED_STATUSES.each do |status_data|
            # If status already exists, map it
            if existing_status = namespace_statuses.find { |s| s.name.downcase == status_data[:name].downcase }
              status_maps_by_namespace[root_namespace_id][status_data[:id]] = existing_status.id
              next
            end

            # Otherwise, prepare to create it
            records_to_insert << {
              namespace_id: root_namespace_id,
              name: status_data[:name],
              color: status_data[:color],
              category: status_data[:category],
              position: status_data[:position],
              created_at: time_now,
              updated_at: time_now
            }
          end
        end

        # Perform batch insert of all missing statuses
        if records_to_insert.any?
          begin
            # Use insert_all which returns primary keys for the created records
            inserted_records = WorkItemCustomStatus.insert_all(
              records_to_insert,
              returning: [:id, :namespace_id, :name]
            )

            # Map newly created statuses to their system defined counterparts
            inserted_records.each do |record|
              namespace_id = record['namespace_id']
              status_name = record['name']
              custom_status_id = record['id']

              # Find corresponding system defined status by name
              system_status = SYSTEM_DEFINED_STATUSES.find { |s| s[:name].downcase == status_name.downcase }

              if system_status
                status_maps_by_namespace[namespace_id][system_status[:id]] = custom_status_id
              end
            end
          rescue ActiveRecord::StatementInvalid => e
            # Log error but continue with existing statuses
            Gitlab::AppLogger.error(
              message: "Error batch creating custom statuses",
              namespace_ids: root_namespace_ids,
              error: e.message,
              migration: self.class.name
            )

            # Fall back to individual creation for better error isolation
            fallback_create_custom_statuses(records_to_insert, status_maps_by_namespace)
          end
        end

        # Fill in any missing mappings from existing statuses
        existing_statuses.each do |status|
          namespace_map = status_maps_by_namespace[status.namespace_id] ||= {}

          # Find corresponding system status
          system_status = SYSTEM_DEFINED_STATUSES.find { |s| s[:name].downcase == status.name.downcase }

          if system_status && !namespace_map.key?(system_status[:id])
            namespace_map[system_status[:id]] = status.id
          end
        end

        status_maps_by_namespace
      end

      # Fallback method to create custom statuses individually if batch insert fails
      #
      # @param [Array<Hash>] records Records that were supposed to be batch inserted
      # @param [Hash] status_maps Maps to update with created status IDs
      def fallback_create_custom_statuses(records, status_maps)
        records.each do |record|
          begin
            custom_status = WorkItemCustomStatus.create!(record)

            # Find corresponding system status
            system_status = SYSTEM_DEFINED_STATUSES.find { |s| s[:name].downcase == custom_status.name.downcase }

            if system_status
              namespace_map = status_maps[custom_status.namespace_id] ||= {}
              namespace_map[system_status[:id]] = custom_status.id
            end
          rescue ActiveRecord::RecordInvalid, ActiveRecord::RecordNotUnique => e
            # Log error but continue with other statuses
            Gitlab::AppLogger.error(
              message: "Error creating individual custom status",
              namespace_id: record[:namespace_id],
              status_name: record[:name],
              error: e.message,
              migration: self.class.name
            )
          end
        end
      end

      # Original method kept for backwards compatibility
      # @param [Integer] root_namespace_id The ID of the root namespace
      # @return [Hash] Mapping from system_defined_status_id to custom_status_id
      def ensure_custom_statuses_exist(root_namespace_id)
        ensure_custom_statuses_exist_for_all([root_namespace_id])[root_namespace_id] || {}
      end

      # Update all work_item_current_statuses records for all namespaces in a single batch operation
      # Either creates new records or updates existing ones with custom_status_id
      #
      # @param [Hash] issues_by_root_namespace Mapping of root_namespace_id to arrays of issue data
      # @param [Hash] custom_statuses_by_namespace Mapping of root_namespace_id to
      #               system_defined_status_id=>custom_status_id maps
      def update_all_work_item_current_statuses(issues_by_root_namespace, custom_statuses_by_namespace)
        return if issues_by_root_namespace.empty? || custom_statuses_by_namespace.empty?

        time_now = Time.current

        # Collect all work item IDs
        all_work_item_ids = issues_by_root_namespace.values.flatten.map { |issue| issue[:id] }

        # Get all existing statuses in one query
        existing_statuses = WorkItemCurrentStatus.where(work_item_id: all_work_item_ids)
        existing_by_work_item = existing_statuses.group_by(&:work_item_id)

        # Prepare data structures for batch operations
        records_to_insert = []
        records_to_update_by_custom_status = {}

        # Process all issues from all namespaces
        issues_by_root_namespace.each do |root_namespace_id, namespace_issues|
          # Get the status map for this namespace
          custom_status_map = custom_statuses_by_namespace[root_namespace_id] || {}
          next if custom_status_map.empty?

          namespace_issues.each do |issue|
            existing = existing_by_work_item[issue[:id]]&.first

            if existing
              # If record exists but custom_status_id is nil and system_defined_status_id exists
              if existing.custom_status_id.nil? && existing.system_defined_status_id.present?
                custom_status_id = custom_status_map[existing.system_defined_status_id]

                if custom_status_id
                  # Group updates by custom_status_id for more efficient update_all operations
                  records_to_update_by_custom_status[custom_status_id] ||= {
                    ids: [],
                    updated_at: time_now
                  }

                  records_to_update_by_custom_status[custom_status_id][:ids] << existing.id
                end
              end
            else
              # Default to "To do" status (system_defined_status_id: 1)
              custom_status_id = custom_status_map[DEFAULT_SYSTEM_STATUS_ID]

              # Only create new record if we have a valid custom_status_id
              if custom_status_id
                records_to_insert << {
                  work_item_id: issue[:id],
                  namespace_id: issue[:namespace_id],
                  system_defined_status_id: DEFAULT_SYSTEM_STATUS_ID,
                  custom_status_id: custom_status_id,
                  updated_at: time_now
                }
              end
            end
          end
        end

        # Perform bulk insert of new records
        if records_to_insert.any?
          begin
            WorkItemCurrentStatus.upsert_all(
              records_to_insert,
              unique_by: :work_item_id,
              on_duplicate: :skip
            )
          rescue ActiveRecord::StatementInvalid => e
            # Log the error but continue with updates
            Gitlab::AppLogger.error(
              message: "Error bulk inserting work_item_current_statuses",
              error: e.message,
              record_count: records_to_insert.size,
              migration: self.class.name
            )

            # Fall back to batch insertions
            fallback_insert_work_item_statuses(records_to_insert)
          end
        end

        # Perform grouped updates for existing records
        records_to_update_by_custom_status.each do |custom_status_id, update_data|
          ids = update_data[:ids]
          updated_at = update_data[:updated_at]

          next if ids.empty?

          begin
            # Update all records with this custom_status_id in one query
            WorkItemCurrentStatus.where(id: ids)
              .update_all(custom_status_id: custom_status_id, updated_at: updated_at)
          rescue ActiveRecord::StatementInvalid => e
            # Log the error but try individual updates
            Gitlab::AppLogger.error(
              message: "Error bulk updating work_item_current_statuses",
              custom_status_id: custom_status_id,
              record_count: ids.size,
              error: e.message,
              migration: self.class.name
            )

            # Fall back to smaller batches
            ids.each_slice(100) do |batch_ids|
              begin
                WorkItemCurrentStatus.where(id: batch_ids)
                  .update_all(custom_status_id: custom_status_id, updated_at: updated_at)
              rescue => e
                # Log the error and continue with next batch
                Gitlab::AppLogger.error(
                  message: "Error updating work_item_current_status batch",
                  custom_status_id: custom_status_id,
                  batch_size: batch_ids.size,
                  error: e.message,
                  migration: self.class.name
                )
              end
            end
          end
        end
      end

      # Fallback method to insert work item statuses in smaller batches
      #
      # @param [Array<Hash>] records Records to insert
      def fallback_insert_work_item_statuses(records)
        records.each_slice(100) do |batch|
          begin
            WorkItemCurrentStatus.upsert_all(
              batch,
              unique_by: :work_item_id,
              on_duplicate: :skip
            )
          rescue => e
            # Log the error but try individual inserts
            Gitlab::AppLogger.error(
              message: "Error inserting work_item_current_statuses batch",
              error: e.message,
              batch_size: batch.size,
              migration: self.class.name
            )

            # Last resort: try one by one
            batch.each do |record|
              begin
                WorkItemCurrentStatus.upsert(
                  record,
                  unique_by: :work_item_id,
                  on_duplicate: :skip
                )
              rescue => e
                # Log the error and continue with next record
                Gitlab::AppLogger.error(
                  message: "Error inserting individual work_item_current_status",
                  work_item_id: record[:work_item_id],
                  error: e.message,
                  migration: self.class.name
                )
              end
            end
          end
        end
      end

      # Original method kept for backwards compatibility
      # @param [Array<Hash>] issues Array of issue data hashes
      # @param [Hash] custom_status_map Mapping from system_defined_status_id to custom_status_id
      def update_work_item_current_statuses(issues, custom_status_map)
        update_all_work_item_current_statuses(
          { 0 => issues }, # Group all issues under a dummy namespace ID
          { 0 => custom_status_map } # Map the dummy namespace ID to the status map
        )
      end
    end
  end
end