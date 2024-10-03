# frozen_string_literal: true

module Ci
  module JobToken
    class AuthorizationLog < ApplicationRecord
      self.table_name = 'ci_authorization_logs'

      validates :project, presence: true
      validates :user, presence: true
      validates :build, presence: true
      validates :ability, presence: true, length: { maximum: 50 }
      validates :policy, presence: true, length: { maximum: 50 }

      belongs_to :project
      belongs_to :build
      belongs_to :user
    end
  end
end
