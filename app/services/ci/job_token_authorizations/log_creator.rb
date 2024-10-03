module Ci
  module JobTokenAuthorizations
    class LogCreator
      attr_reader :user, :params

      def initialize(user, params)
        @user = user
        @params = params
      end

      def execute
        return unless Feature.enabled?(user.ci_job_token_scope.current_project)

        Ci::JobToken::AuthorizationLog.create!(
          project: user.ci_job_token_scope.current_project,
          build: user.ci_job_token_scope.job,
          user: user,
          ability: params[:ability],
          policy: params[:policy].class.to_s
        )
      end
    end
  end
end
