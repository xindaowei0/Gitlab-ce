# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Mutations::Issues::SetAssignees, feature_category: :not_owned do # rubocop:todo RSpec/FeatureCategory -- feature category removed in https://gitlab.com/gitlab-com/www-gitlab-com/-/merge_requests/139669
  include GraphqlHelpers
  context 'when the user does not have permissions' do
    let_it_be(:issue) { create(:issue) }
    let_it_be(:current_user) { create(:user) }
    let_it_be(:assignee) { create(:user) }

    subject(:mutation) { described_class.new(object: nil, context: query_context, field: nil) }

    describe '#resolve' do
      subject do
        mutation.resolve(
          project_path: issue.project.full_path,
          iid: issue.iid,
          operation_mode: Types::MutationOperationModeEnum.default_mode,
          assignee_usernames: [assignee.username]
        )
      end

      it_behaves_like 'permission level for issue mutation is correctly verified'
    end
  end

  it_behaves_like 'an assignable resource' do
    let_it_be(:resource, reload: true) { create(:issue) }
  end
end
