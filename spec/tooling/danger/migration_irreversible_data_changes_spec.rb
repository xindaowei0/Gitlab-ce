# frozen_string_literal: true

require 'danger'
require 'gitlab/dangerfiles/spec_helper'

require_relative '../../../tooling/danger/migration_irreversible_data_changes'
require_relative '../../../tooling/danger/project_helper'

RSpec.describe Tooling::Danger::MigrationIrreversibleDataChanges, feature_category: :tooling do
  include_context "with dangerfile"

  subject(:migration_irreversible_data_changes) { fake_danger.new(helper: fake_helper) }

  let(:fake_danger) { DangerSpecHelper.fake_danger.include(described_class) }
  let(:fake_project_helper) { instance_double(Tooling::Danger::ProjectHelper) }
  let(:comment) { described_class::COMMENT.chomp }
  let(:fixture) { '../fixtures/irreversible_data_changes_migration.txt' }
  let(:file_diff) { File.read(File.expand_path(fixture, __dir__)).split("\n") }

  shared_examples 'adding the proper comments' do
    it 'adds comment at the correct line' do
      matching_lines.each do |line_number|
        expect(migration_irreversible_data_changes).to(
          receive(:markdown).with("\n#{comment}", file: filename, line: line_number)
        )
      end

      migration_irreversible_data_changes.add_comment_for_irreversible_data_changes
    end
  end

  shared_examples 'ignore adding comments' do
    let(:file_diff) do
      [
        '+    define_batchable_model(\'users\').update_all(project_id: nil)',
        '-    define_batchable_model(\'users\').delete_all'
      ]
    end

    let(:file_lines) do
      [
        '  def up',
        '    define_batchable_model(\'users\').update_all(project_id: nil)',
        '  end'
      ]
    end

    it 'does not add comments' do
      expect(migration_irreversible_data_changes).not_to receive(:markdown)

      migration_irreversible_data_changes.add_comment_for_irreversible_data_changes
    end
  end

  describe '#add_comment_for_irreversible_data_changes' do
    let(:file_lines) { file_diff.map { |line| line.delete_prefix('+').delete_prefix('-') } }
    let(:matching_lines) { [11, 14, 17, 19, 20] }

    before do
      allow(migration_irreversible_data_changes).to receive(:project_helper).and_return(fake_project_helper)
      allow(migration_irreversible_data_changes.project_helper).to receive(:file_lines).and_return(file_lines)
      allow(migration_irreversible_data_changes.helper).to receive(:all_changed_files).and_return([filename])
      allow(migration_irreversible_data_changes.helper).to receive(:changed_lines).with(filename).and_return(file_diff)
    end

    context 'when an irreversible data change is performed in a regular migration file' do
      let(:filename) { 'db/migrate/irreversible_data_change_migration.rb' }

      it_behaves_like 'adding the proper comments'
    end

    context 'when an irreversible data change is performed in a post-deployment migration' do
      let(:filename) { 'db/post_migrate/irreversible_data_change_migration.rb' }

      it_behaves_like 'adding the proper comments'
    end

    context 'when a regular migration does not perform any irreversible data changes' do
      let(:filename) { 'db/migrate/irreversible_data_change_migration.rb' }

      it_behaves_like 'ignore adding comments'
    end

    context 'when a post-deployment migration does not perform any irreversible data changes' do
      let(:filename) { 'db/post_migrate/irreversible_data_change_migration.rb' }

      it_behaves_like 'ignore adding comments'
    end

    context 'when data-deletion label is present' do
      let(:filename) { 'db/migrate/irreversible_data_change_migration.rb' }

      before do
        allow(migration_irreversible_data_changes.helper).to receive(:mr_labels).and_return(
          [described_class::DATA_DELETION_LABEL]
        )
      end

      it 'does not add any comment' do
        expect(migration_irreversible_data_changes).not_to receive(:markdown)

        migration_irreversible_data_changes.add_comment_for_irreversible_data_changes
      end
    end
  end
end
