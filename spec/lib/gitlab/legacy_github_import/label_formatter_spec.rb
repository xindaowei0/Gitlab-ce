# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::LegacyGithubImport::LabelFormatter do
  let_it_be(:project) { create(:project, :with_import_url) }
  let(:raw) { { name: 'improvements', color: 'e6e6e6' } }

  subject(:label) { described_class.new(project, raw) }

  describe '#attributes' do
    it 'returns formatted attributes' do
      expect(label.attributes).to eq({
        project: project,
        title: 'improvements',
        color: '#e6e6e6'
      })
    end
  end

  describe '#create!', :aggregate_failures, :clean_gitlab_redis_shared_state do
    let(:store) do
      Import::PlaceholderReferences::Store.new(
        import_source: ::Import::SOURCE_GITHUB,
        import_uid: project.import_state.id
      )
    end

    it 'creates a new label when label does not exist' do
      expect { label.create! }.to change(Label, :count).by(1)
    end

    it 'does not create a new label when label exists' do
      Labels::CreateService.new(name: raw[:name]).execute(project: project)

      expect { label.create! }.not_to change(Label, :count)
    end

    it 'does not push any placeholder references because it does not reference a user' do
      label_user_references = label.attributes.keys & Gitlab::ImportExport::Base::RelationFactory::USER_REFERENCES
      label.create!

      expect(store.empty?).to be(true)
      expect(label_user_references).to be_empty
    end
  end
end
