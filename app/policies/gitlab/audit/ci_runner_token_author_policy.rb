# frozen_string_literal: true

module Gitlab
  module Audit
    class CiRunnerTokenAuthorPolicy < BasePolicy
      desc "CiRunnerTokenAuthor can always be read"
      rule { default }.enable :read_user
    end
  end
end
