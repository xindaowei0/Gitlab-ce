# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Resolvers::WorkItems::TypesResolver, feature_category: :team_planning do
  include GraphqlHelpers

  let_it_be(:current_user) { create(:user) }
  let_it_be(:group) { create(:group, developers: current_user) }
  let_it_be(:project) { create(:project, group: group) }

  let(:args) { {} }

  let(:result) { resolve(described_class, obj: object, args: args) }

  subject(:types_list) { result.map(&:base_type) }

  shared_examples 'arguments validation' do
    context 'when passing multiple arguments' do
      let(:args) { { name: 'ISSUE', filter_unavailable: true } }

      it 'raises an error' do
        expect_graphql_error_to_be_created(
          GraphQL::Schema::Validator::ValidationFailedError,
          'Only one of [name, filterUnavailable] arguments is allowed at the same time.') do
            result
          end
      end
    end
  end

  describe '#resolve' do
    context 'when parent is a group' do
      let(:object) { group }

      it_behaves_like 'arguments validation'
      it_behaves_like 'lists all work item type values'

      it_behaves_like 'filtering work item types by existing name' do
        let(:name) { 'epic' }
        let(:args) { { name: name } }
      end

      it_behaves_like 'allowed work item types for a group' do
        let(:args) { { filter_unavailable: true } }
      end
    end

    context 'when parent is a project' do
      let(:object) { project }

      it_behaves_like 'arguments validation'
      it_behaves_like 'lists all work item type values'

      it_behaves_like 'filtering work item types by existing name' do
        let(:name) { 'issue' }
        let(:args) { { name: name } }
      end

      it_behaves_like 'allowed work item types for a project' do
        let(:args) { { filter_unavailable: true } }
      end
    end
  end
end
