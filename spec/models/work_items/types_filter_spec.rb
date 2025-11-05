# frozen_string_literal: true

require 'spec_helper'

RSpec.describe WorkItems::TypesFilter, feature_category: :team_planning do
  subject(:type_filter) { described_class.new(container: container) }

  context 'when the container is a user namespace' do
    let_it_be(:container) { create(:user, :with_namespace).namespace }

    it 'returns empty list' do
      expect(type_filter.allowed_types).to be_blank
    end
  end

  context 'when the container is a project' do
    let_it_be(:container) { create(:project) }

    it_behaves_like 'allowed work item types for a project' do
      subject(:types_list) { type_filter.allowed_types.to_a }
    end
  end

  context 'when the container is a group' do
    let_it_be(:container) { create(:group) }

    it_behaves_like 'allowed work item types for a group' do
      subject(:types_list) { type_filter.allowed_types.to_a }
    end
  end
end
