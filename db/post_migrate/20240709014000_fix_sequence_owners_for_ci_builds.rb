# frozen_string_literal: true

# Somehow in the course of converting primary keys from int to bigint or
# when partitioning CI tables, a number of sequences somehow got
# assigned to the p_ci_builds table. This migration fixes the sequence
# ownership based on the ideas in
# https://wiki.postgresql.org/wiki/Fixing_Sequences.
class FixSequenceOwnersForCiBuilds < Gitlab::Database::Migration[2.2]
  milestone '17.3'

  def up
    # First find only the sequences owned either by ci_builds or ci_builds_p.
    sequences = find_sequences_owned_by_ci_builds.to_a.pluck('seq_name')
    # Scan the system catalog to determine:
    # 1. All the sequences in the database.
    # 2. For each sequence, compute the correct ALTER SEQUENCE command to update the owner.
    #
    # We only select the matching sequences from above in order to minimize
    # the changes needed.
    statements = alter_sql_statements.to_a
                   .select { |result| sequences.include?(result['seq_name']) }
                   .pluck('statement')

    statements.each do |statement|
      execute(statement)
    end
  end

  def down; end

  private

  def find_sequences_owned_by_ci_builds
    select_all(<<-SQL)
      SELECT s.relname AS seq_name,
             t.relname AS table_name,
             a.attname AS col_name
      FROM pg_class s
      JOIN pg_depend d ON d.objid=s.oid
      AND d.classid='pg_class'::regclass
      AND d.refclassid='pg_class'::regclass
      JOIN pg_class t ON t.oid=d.refobjid
      JOIN pg_namespace n ON n.oid=t.relnamespace
      JOIN pg_attribute a ON a.attrelid=t.oid
      AND a.attnum=d.refobjsubid
      WHERE s.relkind='S'
        AND d.deptype='a'
        AND (t.relname = 'ci_builds' OR t.relname = 'p_ci_builds');
    SQL
  end

  def alter_sql_statements
    # Derived from https://wiki.postgresql.org/wiki/Fixing_Sequences
    select_all(<<~SQL)
  SELECT seq_name,
    ('ALTER SEQUENCE ' || quote_ident(min(schema_name)) || '.' || quote_ident(min(seq_name))
    || ' OWNED BY ' || quote_ident(min(table_name)) || '.' || quote_ident(min(column_name)) || ';') AS statement
  FROM (
    SELECT
      n.nspname AS schema_name,
      c.relname AS table_name,
      a.attname AS column_name,
      substring(pg_get_expr(d.adbin, d.adrelid) from 'nextval\\(''([^'']*)''(::text|::regclass)?\\)') AS seq_name
    FROM pg_catalog.pg_class c
    JOIN pg_catalog.pg_attribute a ON c.oid = a.attrelid
    JOIN pg_catalog.pg_attrdef d ON a.attrelid = d.adrelid AND a.attnum = d.adnum
    JOIN pg_catalog.pg_namespace n ON c.relnamespace = n.oid
    WHERE pg_catalog.has_schema_privilege(n.oid, 'USAGE')
      AND n.nspname NOT LIKE 'pg\\_%'
      AND pg_catalog.has_table_privilege(c.oid, 'SELECT')
      AND NOT a.attisdropped
      AND pg_get_expr(d.adbin, d.adrelid) ~ '^nextval'
  ) seq
  GROUP BY seq_name
  HAVING count(*) = 1;
    SQL
  end
end
