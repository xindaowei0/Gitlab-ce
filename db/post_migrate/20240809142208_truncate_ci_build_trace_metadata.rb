# frozen_string_literal: true

class TruncateCiBuildTraceMetadata < Gitlab::Database::Migration[2.2]
  milestone '17.4'
  disable_ddl_transaction!

  def up
    return unless Gitlab::Database.gitlab_schemas_for_connection(connection).include?(:gitlab_ci)

    execute('TRUNCATE TABLE ci_build_trace_metadata')
  end

  def down; end
end
