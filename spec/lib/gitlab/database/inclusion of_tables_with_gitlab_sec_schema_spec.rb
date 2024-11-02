# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'inclusion of tables with gitlab_sec schema', feature_category: :vulnerability_management do
  # During the decomposition of Sec related tables into gitlab_sec we want to ensure all tables tied
  # to `gitlab_sec` schema are properly configured.
  # As part of this, we ensure the base class is properly configured and all gitlab_main FKs are decomposed.

  # Specific tables can be exempted from this requirement, and such tables must be added to the `exempted_tables` list.
  let!(:exempted_tables) do
    []
  end

  let!(:starting_from_milestone) { 16.7 }

  it 'ensures tables belonging to `gitlab_sec` schema are properly configured' do
    tables_having_gitlab_sec_schema.each do |table|
      table.classes.each do |klass|
        expect(
          klass.constantize.is_a?(Gitlab::Database::SecApplicationRecord)
        ).to be_true, error_message(table.table_name)
      end
    end
  end

  it 'only allows tables having `gitlab_main` as its schema in `exempted_tables`', :aggregate_failures do
    tables_having_gitlab_main_schema = gitlab_main_schema_tables.map(&:table_name)

    exempted_tables.each do |exempted_table|
      expect(tables_having_gitlab_main_schema).to include(exempted_table),
        "`#{exempted_table}` does not have `gitlab_main` as its schema.
        Please remove this table from the `exempted_tables` list."
    end
  end

  private

  def error_message(table_name)
    <<~HEREDOC
      The table `#{table_name}` has been added with `gitlab_sec` schema but
      does not inherit from the correct ActiveRecord connection base class.

      Please see issue https://gitlab.com/gitlab-org/gitlab/-/issues/483554 to understand why this change is being enforced.
    HEREDOC
  end

  def tables_having_gitlab_main_schema
    ::Gitlab::Database::Dictionary.entries.find_all_by_schema('gitlab_sec')
  end
end
