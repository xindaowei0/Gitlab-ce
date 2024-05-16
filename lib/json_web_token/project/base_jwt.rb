# frozen_string_literal: true

module JSONWebToken
  module Project
    class BaseJwt < ::JSONWebToken::RSAToken
      def initialize(project:, user:, key_file:)
        super(key_file)

        @project = project
        @user = user
      end

      def payload
        super.merge(custom_claims)
      end

      private

      attr_reader :project, :user

      delegate :namespace, to: :project

      def custom_claims
        {
          namespace_id: namespace.id.to_s,
          namespace_path: namespace.full_path,
          project_id: project.id.to_s,
          project_path: project.full_path,
          user_id: user&.id.to_s,
          user_login: user&.username,
          user_email: user&.email,
          user_access_level: user_access_level
        }
      end

      def user_access_level
        return unless user

        project.team.human_max_access(user.id)&.downcase
      end
    end
  end
end
