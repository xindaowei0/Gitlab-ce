# frozen_string_literal: true

require 'spec_helper'
require './keeps/generate_rubocop_todos'

RSpec.describe Keeps::GenerateRubocopTodos, feature_category: :tooling do
  let(:rake_task) { instance_double(Rake::Task) }
  let(:roulette) { instance_double(Keeps::Helpers::Roulette) }
  let(:backend_reviewer) { 'john_doe' }

  subject(:keep) { described_class.new }

  before do
    allow(keep).to receive(:roulette).and_return(roulette)
    allow(roulette).to receive(:random_reviewer_for).with('reviewer::backend').and_return(backend_reviewer)
    allow(Rake::Task).to receive(:[]).with('rubocop:todo:generate').and_return(rake_task)
  end

  describe '#each_change' do
    it 'yields a Gitlab::Housekeeper::Change', :freeze_time do
      expect(Gitlab::Application).to receive(:load_tasks)
      expect(rake_task).to receive(:invoke)

      change = keep.each_change(&:itself)

      expect(change).to be_a(Gitlab::Housekeeper::Change)
      expect(change.title).to eq(described_class::TITLE)
      expect(change.description).to eq(described_class::DESCRIPTION)
      expect(change.identifiers).to eq(keep.send(:change_identifiers))
      expect(change.changed_files).to contain_exactly('.rubocop_todo')
      expect(change.reviewers).to eq([backend_reviewer])
      expect(change.labels).to eq(keep.send(:labels))
    end
  end
end
