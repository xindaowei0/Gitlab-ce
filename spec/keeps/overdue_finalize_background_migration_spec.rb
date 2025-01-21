# frozen_string_literal: true

require 'spec_helper'
require './keeps/overdue_finalize_background_migration'

MigrationRecord = Struct.new(:id, :finished_at, :updated_at)

RSpec.describe Keeps::OverdueFinalizeBackgroundMigration, feature_category: :tooling do
  subject(:keep) { described_class.new }

  describe '#initialize_change' do
    let(:migration) { { 'feature_category' => 'shared' } }
    let(:feature_category) { migration['feature_category'] }
    let(:migration_record) { MigrationRecord.new(id: 1, finished_at: "2020-04-01 12:00:01") }
    let(:job_name) { "test_background_migration" }
    let(:last_migration_file) { "db/post_migrate/20200331140101_queue_test_background_migration.rb" }
    let(:groups_helper) { instance_double(::Keeps::Helpers::Groups) }
    let(:identifiers) { [described_class.new.class.name.demodulize, job_name] }

    subject(:change) { keep.initialize_change(migration, migration_record, job_name, last_migration_file) }

    before do
      allow(groups_helper).to receive(:labels_for_feature_category)
        .with(feature_category)
        .and_return([])

      allow(groups_helper).to receive(:pick_reviewer_for_feature_category)
        .with(feature_category, identifiers)
        .and_return("random-engineer")

      allow(keep).to receive(:groups_helper).and_return(groups_helper)
    end

    it 'returns a Gitlab::Housekeeper::Change', :aggregate_failures do
      expect(change).to be_a(::Gitlab::Housekeeper::Change)
      expect(change.title).to eq("Finalize migration #{job_name}")
      expect(change.identifiers).to eq(identifiers)
      expect(change.labels).to eq(['maintenance::removal'])
      expect(change.reviewers).to eq(['random-engineer'])
    end
  end

  describe '#change_description' do
    let(:migration_record) { MigrationRecord.new(id: 1, finished_at: "2020-04-01 12:00:01") }
    let(:job_name) { "test_background_migration" }
    let(:last_migration_file) { "db/post_migrate/20200331140101_queue_test_background_migration.rb" }

    subject(:description) { keep.change_description(migration_record, job_name, last_migration_file) }

    context 'when migration code is present' do
      before do
        allow(keep).to receive(:migration_code_present?).and_return(true)
      end

      it 'does not contain a warning' do
        expect(description).not_to match(/^### Warning/)
      end
    end

    context 'when migration code is absent' do
      before do
        allow(keep).to receive(:migration_code_present?).and_return(false)
      end

      it 'does contain a warning' do
        expect(description).to match(/^### Warning/)
      end
    end
  end

  describe '#migration_finalized?' do
    let(:job_name) { "test_background_migration" }

    before do
      allow(File).to receive(:read)
        .with(/.*overdue_finalize_background_migration\.yml$/)
        .and_return("---\nsome: config\n")
    end

    context 'when migration contains finalization markers' do
      before do
        allow(keep).to receive(:`).with("git grep --name-only \"#{job_name}\"")
          .and_return("path/to/migration_file.rb\n")

        allow(File).to receive(:read)
          .with("path/to/migration_file.rb")
          .and_return("ensure_batched_background_migration_is_finished")
      end

      it 'returns true when ensure_batched_background_migration_is_finished is present' do
        expect(keep.migration_finalized?(job_name)).to be true
      end

      it 'returns true when no-op is present' do
        allow(File).to receive(:read)
          .with("path/to/migration_file.rb")
          .and_return("no-op")

        expect(keep.migration_finalized?(job_name)).to be true
      end
    end

    context 'when migration does not contain finalization markers' do
      before do
        allow(keep).to receive(:`).with("git grep --name-only \"#{job_name}\"")
          .and_return("path/to/migration_file.rb\n")

        allow(File).to receive(:read)
          .with("path/to/migration_file.rb")
          .and_return("some other content")
      end

      it 'returns false' do
        expect(keep.migration_finalized?(job_name)).to be false
      end
    end

    context 'when no matching files are found' do
      before do
        allow(keep).to receive(:`).with("git grep --name-only \"#{job_name}\"")
          .and_return("")
      end

      it 'returns false' do
        expect(keep.migration_finalized?(job_name)).to be false
      end
    end
  end
end
