# frozen_string_literal: true

# Original file https://github.com/doorkeeper-gem/doorkeeper/blob/main/lib/doorkeeper/orm/active_record/access_token.rb

module Doorkeeper # rubocop:disable Gitlab/BoundedContexts -- Override from a gem
  class AccessToken < ::ApplicationRecord
    include Doorkeeper::Orm::ActiveRecord::Mixins::AccessToken
    include SafelyChangeColumnDefault
    include Sortable
    include Gitlab::SQL::Pattern
    include CreatedAtFilterable

    columns_changing_default :organization_id

    belongs_to :organization, class_name: 'Organizations::Organization', optional: false
    belongs_to :resource_owner, class_name: 'User'
    scope :preload_users, -> { preload(:resource_owner) }
    scope :for_users, ->(users) { where(resource_owner: users) }

    scope :expires_after, ->(time) {
      where.not(expires_in: nil)
        .where("oauth_access_tokens.created_at + oauth_access_tokens.expires_in * INTERVAL '1 second' > :time",
          time: time)
    }

    scope :expires_before, ->(time) {
      where.not(expires_in: nil)
        .where("oauth_access_tokens.created_at + oauth_access_tokens.expires_in * INTERVAL '1 second' < :time",
          time: time)
    }

    scope :revoked, -> { where.not(revoked_at: nil) }
    scope :revoked_after, ->(date) { where(arel_table[:revoked_at].gteq(date)) }
    scope :not_revoked, -> { where(revoked_at: nil) }

    def self.search(query)
      fuzzy_search(query, [:scopes])
    end

    def expires?
      true
    end
  end
end
