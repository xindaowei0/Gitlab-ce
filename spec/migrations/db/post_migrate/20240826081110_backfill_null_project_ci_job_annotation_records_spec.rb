# frozen_string_literal: true

require 'spec_helper'
require_migration!

# rubocop:disable RSpec/FactoriesInMigrationSpecs -- not sure why this cop is failing yet
RSpec.describe BackfillNullProjectCiJobAnnotationRecords, migration: :gitlab_ci, feature_category: :job_artifacts do
  let(:builds_table) { table(:p_ci_builds, database: :ci, primary_key: :id) }
  let(:annotations_table) { table(:p_ci_job_annotations, database: :ci, primary_key: :id) }

  let!(:build) { builds_table.create!(name: "build", project_id: 1, partition_id: 100) }
  let!(:annotations1) { annotations_table.create!(name: "annotations1", job_id: build.id, partition_id: 100) }
  let!(:annotations2) { annotations_table.create!(name: "annotations2", job_id: build.id, partition_id: 100) }

  describe '#up' do
    it 'backfills when annotations without project' do
      expect { migrate! }
        .to change { annotations1.reload.project_id }.from(nil).to(build.project_id)
        .and change { annotations2.reload.project_id }.from(nil).to(build.project_id)
    end
  end
end
# rubocop:enable RSpec/FactoriesInMigrationSpecs
