# frozen_string_literal: true

module API
  class UserCounts < Grape::API
    include IssuablesHelper

    helpers IssuablesHelper

    resource :user_counts do
      desc 'Return the user specific counts' do
        detail 'Open MR Count'
      end
      get do
        forbidden!('Unauthorized access') unless can?(current_user, :read_users_list)

        merge_requests_count = assigned_issuables_count(:merge_requests)
        user_counts = {
          merge_requests: merge_requests_count
        }
      end
    end
  end
end
