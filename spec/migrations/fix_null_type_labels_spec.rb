# frozen_string_literal: true

require 'spec_helper'
require Rails.root.join('db', 'post_migrate', '20190131122559_fix_null_type_labels')

describe FixNullTypeLabels, :migration do
  RSpec::Matchers.define_negated_matcher :not_change, :change

  # rubocop:disable RSpec/FactoriesInMigrationSpecs
  let(:migration) { described_class.new }
  let(:project) { create(:project) }
  let(:group) { create(:group) }
  let!(:template_label) { Label.create(title: 'template', template: true) }
  let!(:project_label) { create(:label, project: project) }
  let!(:group_label) { create(:group_label, group: group) }
  let!(:broken_label_1) { create(:label, project: project, type: nil) }
  let!(:broken_label_2) { create(:label, project: project, type: nil) }
  # rubocop:enable RSpec/FactoriesInMigrationSpecs

  describe '#up' do
    it 'fix labels with type missing' do
      migration.up

      expect(broken_label_1.reload.type).to eq('ProjectLabel')
      expect(broken_label_2.reload.type).to eq('ProjectLabel')
    end

    it 'does not change labels out of scope' do
      expect { migration.up }
        .to not_change { template_label }
        .and not_change { project_label }
        .and not_change { group_label }
    end
  end
end
