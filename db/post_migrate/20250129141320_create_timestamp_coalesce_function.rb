# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class CreateTimestampCoalesceFunction < Gitlab::Database::Migration[2.2]
  include Gitlab::Database::SchemaHelpers

  milestone '17.9'

  FUNCTION_NAME = 'timestamp_coalesce'

  def up
    execute(<<~SQL)
      CREATE OR REPLACE FUNCTION #{FUNCTION_NAME}(
          t1 TIMESTAMPTZ,
          t2 ANYELEMENT
      ) RETURNS TIMESTAMP AS $$
      BEGIN
          IF pg_typeof(t2)::TEXT = 'timestamp with time zone' THEN
              RETURN COALESCE(t1, t2::TIMESTAMPTZ AT TIME ZONE 'UTC');
          ELSIF pg_typeof(t2)::TEXT = 'timestamp without time zone' THEN
              RETURN COALESCE(t1::TIMESTAMP, t2);
          ELSE
              RAISE EXCEPTION 'Unsupported data type: %, expected TIMESTAMP or TIMESTAMPTZ', pg_typeof(t2)::TEXT;
          END IF;
      END;
      $$ LANGUAGE plpgsql IMMUTABLE;
    SQL
  end

  def down
    drop_function(FUNCTION_NAME)
  end
end
