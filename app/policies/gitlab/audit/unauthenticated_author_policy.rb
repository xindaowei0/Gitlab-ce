# frozen_string_literal: true

module Gitlab
  module Audit
    class UnauthenticatedAuthorPolicy < BasePolicy
      desc "UnauthenticatedAuthor can always be read"
      rule { default }.enable :read_user
    end
  end
end
