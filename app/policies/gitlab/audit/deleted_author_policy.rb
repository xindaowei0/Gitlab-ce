# frozen_string_literal: true

module Gitlab
  module Audit
    class DeletedAuthorPolicy < BasePolicy
      desc "DeletedAuthor can always be read"
      rule { default }.enable :read_user
    end
  end
end
