# frozen_string_literal: true

module Gitlab
  module Import
    class PlaceholderUserCreator
      delegate :import_type, :namespace, :source_user_identifier, :source_name, :source_username, to: :source_user,
        private: true

      def self.placeholder_email?(email)
        email && email.end_with?("_placeholder_user@noreply.#{Settings.gitlab.host}")
      end

      def initialize(source_user)
        @source_user = source_user
      end

      def execute
        user = User.new(
          user_type: :placeholder,
          name: placeholder_name,
          username: username_and_email_generator.username,
          email: username_and_email_generator.email
        )

        user.assign_personal_namespace(namespace.organization)
        user.save!

        user
      end

      def placeholder_name
        # Some APIs don't expose users' names, so set a default if it's nil
        return "Placeholder #{import_type} Source User" unless source_name

        "Placeholder #{source_name.slice(0, 127)}"
      end

      private

      attr_reader :source_user

      def username_and_email_generator
        @generator ||= Gitlab::Utils::UsernameAndEmailGenerator.new(
          username_prefix: username_prefix,
          email_domain: "noreply.#{Gitlab.config.gitlab.host}",
          random_segment: nil
        )
      end

      def username_prefix
        "#{valid_username_segment}_placeholder_user"
      end

      # Some APIs don't expose users' usernames, so set a fallback if it's nil
      def valid_username_segment
        return fallback_username_segment unless source_username

        sanitized_source_username = source_username.gsub(/[^A-Za-z0-9]/, '')
        return fallback_username_segment if sanitized_source_username.empty?

        sanitized_source_username.slice(0, User::MAX_USERNAME_LENGTH - 55)
      end

      def fallback_username_segment
        @fallback_username_segment ||= [
          import_type,
          Zlib.crc32([namespace.path, source_user_identifier].join).to_s(16)
        ].join('_')
      end
    end
  end
end
