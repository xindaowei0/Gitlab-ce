# frozen_string_literal: true

require 'spec_helper'
require_migration!

RSpec.describe FixPickUpAtCiDeletedObjects,
  migration: :gitlab_ci,
  feature_category: :job_artifacts,
  migration_version: 20240911073808 do
  let(:deleted_objects) { table(:ci_deleted_objects, database: :ci) }
  let(:connection) { deleted_objects.connection }

  let!(:deleted_object1) do
    deleted_objects.create!(pick_up_at: 1.year.from_now, store_dir: "dir", file: "file", project_id: -1)
  end

  let!(:deleted_object2) do
    deleted_objects.create!(pick_up_at: 2.years.from_now, store_dir: "dir", file: "file", project_id: -1)
  end

  describe '#up' do
    it 'resets pick_up_at values if invalid' do
      freeze_time do
        expect { migrate! }
          .to change { deleted_object1.reload.pick_up_at }.to(1.hour.from_now)
          .and change { deleted_object2.reload.pick_up_at }.to(1.hour.from_now)
      end
    end
  end
end
