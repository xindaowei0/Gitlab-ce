# frozen_string_literal: true

# Initially being designed for use in app/controllers/repositories/git_http_controller.rb
# for caching GitAccess in back to back git requests that happen for a single git pull/clone.
# The endpoints in the requests are GitHttpController#upload_pack and GitHttpController#info_refs.
#
# This file uses the term "actor" but this should not be confused with feature flag actors. In this file the actor
# represents the entity for whom we are checking access.

module Gitlab
  module Repositories
    class GitAccessCacheKey
      KEY_START = 'git_http_access_check'

      attr_reader :actor,
        :authentication_abilities,
        :authentication_result_type,
        :git_command,
        :container,
        :cache_key

      def initialize(actor:, git_command:, container:, authentication_abilities:, authentication_result_type:)
        @actor = actor
        @authentication_abilities = authentication_abilities
        @authentication_result_type = authentication_result_type
        @git_command = git_command
        @container = container
        @cache_key = generate_key
      end

      def generate_key
        key_components = [
          KEY_START,
          git_cmd_key,
          actor_cache_key,
          container_cache_key,
          auth_abilities_hash,
          authentication_result_type
        ].compact

        key_components.join(':')
      end

      private

      def git_cmd_key
        "cmd:#{git_command}"
      end

      # The purpose of this method is to keep the cache key size under control.
      # Auth abilities hash could be variable length so this keeps it to 8.
      def auth_abilities_hash
        abilities = authentication_abilities.sort.join(',')
        hex = OpenSSL::Digest::SHA256.hexdigest(abilities)[0..7]
        "aa:#{hex}"
      end

      def container_cache_key
        return 'no-container' unless container

        # Use shorter cache key for container
        "#{container.class.name.downcase}:#{container.id}:#{container.updated_at.to_i}"
      end

      def actor_cache_key
        case actor
        when User
          "u:#{actor.id}:#{actor.updated_at.to_i}"
        when :ci
          'ci'
        end
      end
    end
  end
end
