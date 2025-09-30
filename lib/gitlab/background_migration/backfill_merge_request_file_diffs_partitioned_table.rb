# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    # rubocop: disable Migration/BatchedMigrationBaseClass -- This is indirectly deriving from the correct base class
    class BackfillMergeRequestFileDiffsPartitionedTable < BackfillPartitionedTable
      extend ::Gitlab::Utils::Override

      feature_category :source_code_management

      override :copy_relation
      def copy_relation(relation)
        connection.execute(<<~SQL)
          INSERT INTO #{destination_table} (#{column_listing})
          #{relation.select(column_listing).to_sql}
          FOR UPDATE
          ON CONFLICT (#{conflict_targets}) DO NOTHING
        SQL
      end
    end
    # rubocop: enable Migration/BatchedMigrationBaseClass
  end
end
