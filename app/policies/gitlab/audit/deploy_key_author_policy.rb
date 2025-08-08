# frozen_string_literal: true

module Gitlab
  module Audit
    class DeployKeyAuthorPolicy < BasePolicy
      desc "DeployKeyAuthor can always be read"
      rule { default }.enable :read_user
    end
  end
end
