# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Resolvers::WorkItems::TypesResolver do
  include GraphqlHelpers

  let_it_be(:current_user) { create(:user) }
  let_it_be(:group)        { create(:group, developers: current_user) }
  let_it_be(:project)      { create(:project, group: group) }

  shared_examples 'a work item type resolver' do
    let(:args) { {} }

    subject(:result) { resolve(described_class, obj: object, args: args) }

    it 'returns all work item types' do
      expect(result.to_a).to match(WorkItems::Type.order_by_name_asc)
    end

    context 'when filtering by type name' do
      let(:args) { { name: 'TASK' } }

      it 'returns type with the given name' do
        expect(result.to_a).to contain_exactly(WorkItems::Type.default_by_type(:task))
      end
    end
  end

  describe '#resolve' do
    before do
      stub_feature_flags(hide_incident_management_features: false)
    end

    context 'when parent is a group' do
      let(:object) { group }

      it_behaves_like 'a work item type resolver'
    end

    context 'when parent is a project' do
      let(:object) { project }

      it_behaves_like 'a work item type resolver'
    end

    context 'when incident types are hidden via feature flag' do
      let(:object) { project }

      before do
        stub_feature_flags(hide_incident_management_features: true)
      end

      it 'excludes the incident type from the result' do
        result_types = resolve(described_class, obj: object, args: {})
        base_types = result_types.map(&:base_type)

        expect(base_types).not_to include('incident')
      end
    end
  end
end
