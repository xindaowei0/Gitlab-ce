# frozen_string_literal: true

namespace :ci do
  namespace :job_tokens do
    task check_policies: :environment do
      require_relative './job_tokens'

      Tasks::Ci::JobTokens::CheckPoliciesTask.new.run
    end
  end
end
