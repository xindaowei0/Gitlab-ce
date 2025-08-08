# frozen_string_literal: true

module Gitlab
  module Audit
    class DeployTokenAuthorPolicy < BasePolicy
      desc "DeployTokenAuthor can always be read"
      rule { default }.enable :read_user
    end
  end
end
