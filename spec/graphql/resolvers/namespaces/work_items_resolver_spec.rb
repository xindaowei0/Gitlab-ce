# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Resolvers::Namespaces::WorkItemsResolver, feature_category: :team_planning do
  include GraphqlHelpers

  let_it_be(:project_namespace) { create(:project_namespace) }
  let_it_be(:current_user)      { create(:user, developer_of: project_namespace.project) }

  def resolve_items(args = {}, obj = group, context = { current_user: current_user })
    resolve(described_class, obj: obj, args: args, ctx: context, arg_style: :internal)
  end

  context 'with a project namespace' do
    let_it_be(:project_work_item) { create(:work_item, project: project_namespace.project) }

    it 'filters out group level params' do
      # Expect that the include_ancestors param has been filtered out
      expect(::WorkItems::WorkItemsFinder).to receive(:new).with(current_user, {}).and_call_original

      expect(resolve_items({ include_ancestors: true }, project_namespace)).to contain_exactly(project_work_item)
    end
  end

  context 'with a user namespace' do
    let_it_be(:user_namespace) { create(:user_namespace) }

    it 'raises an error' do
      expect_graphql_error_to_be_created(Gitlab::Graphql::Errors::ArgumentError,
        'Cannot be called for a user namespace.') do
        resolve_items({}, user_namespace)
      end
    end
  end
end
