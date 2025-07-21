# frozen_string_literal: true

module Admin
  class DatabaseDiagnosticsController < Admin::ApplicationController
    feature_category :database
    authorize! :read_admin_database_diagnostics,
      only: %i[index run_collation_check collation_check_results run_schema_check schema_check_results]

    def index
      # Just render the view
    end

    def run_collation_check
      # For now, just respond with success
      # In the future, this will likely trigger a background job
      respond_to do |format|
        format.json { render json: { status: 'scheduled' } }
      end
    end

    def run_schema_check
      # For now, just respond with success
      # In the future, this will likely trigger a background job
      respond_to do |format|
        format.json { render json: { status: 'scheduled' } }
      end
    end

    def schema_check_results
      render json: {
        indexIssues: index_issues,
        tableIssues: [],
        foreignKeyIssues: [],
        sequenceIssues: []
      }
    end

    def index_issues
      database_model = Gitlab::Database.database_base_models[Gitlab::Database::MAIN_DATABASE_NAME]

      database = Gitlab::Schema::Validation::Sources::Database.new(database_model.connection)

      stucture_sql_path = Rails.root.join('db/structure.sql')
      structure_sql = Gitlab::Schema::Validation::Sources::StructureSql.new(stucture_sql_path)

      index_validators = [Gitlab::Schema::Validation::Validators::MissingIndexes]

      inconsistencies = Gitlab::Schema::Validation::Runner.new(structure_sql, database,
        validators: index_validators).execute
      inconsistencies.map(&:error_message)
    end

    def collation_check_results
      # Mock database results
      mock_database_results = {
        'main' => {
          'collation_mismatches' => [
            {
              'collation_name' => 'en_US.UTF-8',
              'provider' => 'c',
              'stored_version' => '2.28',
              'actual_version' => '2.31'
            }
          ],
          'corrupted_indexes' => [
            {
              'index_name' => 'index_projects_on_name',
              'table_name' => 'projects',
              'affected_columns' => 'name',
              'index_type' => 'btree',
              'is_unique' => true,
              'size_bytes' => 1234567,
              'corruption_types' => ['structural'],
              'needs_deduplication' => false
            },
            {
              'index_name' => 'index_users_on_name',
              'table_name' => 'users',
              'affected_columns' => 'name',
              'index_type' => 'btree',
              'is_unique' => true,
              'size_bytes' => 5678901,
              'corruption_types' => %w[structural duplicates],
              'needs_deduplication' => true
            }
          ]
        },
        'ci' => {
          'collation_mismatches' => [],
          'corrupted_indexes' => [
            {
              'index_name' => 'index_ci_builds_on_name',
              'table_name' => 'ci_builds',
              'affected_columns' => 'name',
              'index_type' => 'btree',
              'is_unique' => false,
              'size_bytes' => 9876543,
              'corruption_types' => ['structural'],
              'needs_deduplication' => false
            }
          ]
        }
      }

      # Structured response with metadata separate from database results
      render json: {
        metadata: {
          last_run_at: Time.current.iso8601
        },
        databases: mock_database_results
      }
    end
  end
end
