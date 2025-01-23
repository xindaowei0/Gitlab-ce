# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Resolvers::Users::RecentIssuesResolver, feature_category: :user_profile do
  include GraphqlHelpers

  describe '#resolve', :clean_gitlab_redis_shared_state do
    let_it_be(:user) { create(:user) }
    let_it_be(:project) { create(:project) }
    let_it_be(:recently_viewed_issue1) { create(:issue, project: project, author: user) }
    let_it_be(:recently_viewed_issue2) { create(:issue, project: project, author: user) }
    let_it_be(:unviewed_issue) { create(:issue, project: project, author: user) }
    let_it_be(:finder) { ::Gitlab::Search::RecentIssues.new(user: user) }

    it 'returns recently viewed items' do
      finder.log_view(recently_viewed_issue1)
      finder.log_view(recently_viewed_issue2)

      resolved_issues = resolve_recent_issues(current_user: user)
      expect(resolved_issues).to contain_exactly(recently_viewed_issue1, recently_viewed_issue2)
      expect(resolved_issues).not_to include(unviewed_issue)
    end
  end

  def resolve_recent_issues(current_user:)
    resolve(described_class, ctx: { current_user: current_user })
  end
end
