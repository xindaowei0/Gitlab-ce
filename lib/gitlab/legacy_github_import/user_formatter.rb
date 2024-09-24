# frozen_string_literal: true

module Gitlab
  module LegacyGithubImport
    class UserFormatter
      include Gitlab::Utils::StrongMemoize

      attr_reader :client, :raw

      GITEA_GHOST_EMAIL = 'ghost_user@gitea_import_dummy_email.com'

      def initialize(client, raw, project)
        @client = client
        @raw = raw
        @project = project
      end

      def id
        raw[:id]
      end

      def login
        raw[:login]
      end

      def gitlab_id
        if Feature.enabled?(:gitea_user_mapping, @project)
          gitlab_user&.id
        else
          find_by_email
        end
      end
      strong_memoize_attr :gitlab_id

      private

      def ghost_user?
        raw[:login] == 'Ghost' && raw[:id] == -1
      end

      def fetch_gitea_user
        # Gitea marks deleted users as 'Ghost' users and removes them from
        # their system. So for Gitea 'Ghost' users  we need to assign a dummy
        # email address to avoid querying the Gitea api for a non existing user
        user_hash = {}

        if ghost_user?
          user_hash[:login] = user_hash[:full_name] = raw[:login]
          user_hash[:email] = GITEA_GHOST_EMAIL
        else
          user_hash = client.user(raw[:login]).to_h.slice(:id, :login, :full_name, :email)
        end

        user_hash
      end

      def find_by_email
        email = fetch_gitea_user[:email]

        return unless email

        User.find_by_any_email(email)
            .try(:id)
      end

      def gitlab_user
        return if ghost_user?

        gitea_user = fetch_gitea_user

        source_user = source_user_mapper.find_or_create_source_user(
          source_name: gitea_user[:login],
          source_username: gitea_user[:full_name],
          source_user_identifier: raw[:id]
        )

        source_user.placeholder_user
      end
      strong_memoize_attr :gitlab_user

      def source_user_mapper
        @source_user_mapper ||= Gitlab::Import::SourceUserMapper.new(
          namespace: @project.root_ancestor,
          import_type: @project.import_type,
          source_hostname: client.host
        )
      end
    end
  end
end
