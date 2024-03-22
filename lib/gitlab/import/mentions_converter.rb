# frozen_string_literal: true

module Gitlab
  module Import
    class MentionsConverter
      include UserFromMention

      GITLAB_MENTIONS_REGEX = User.reference_pattern
      BITBUCKET_MENTIONS_REGEX = /(?<=@)(\{.+?\})/
      MENTION_PLACEHOLDER = '~GITLAB_MENTION_PLACEHOLDER~'

      attr_reader :importer, :project_id, :project_creator

      def initialize(importer, project)
        @importer = importer
        @project_id = project.id
        @project_creator = project.creator
      end

      def convert(text)
        replace_mentions(text.dup)
      end

      private

      def replace_mentions(text)
        mentions = pluck_mentions_from_text(text)
        altered_mentions = []

        mentions.each do |mention|
          user = user_from_cache(mention)
          replacement_mention =
            if user.is_a?(User)
              "#{MENTION_PLACEHOLDER}#{user.username}"
            elsif user
              "`#{MENTION_PLACEHOLDER}#{user}`"
            else
              "`#{MENTION_PLACEHOLDER}#{mention}`"
            end

          altered_mentions << [mention, replacement_mention]
        end

        altered_mentions.each do |original_mention, altered_mention|
          text.sub!("@#{original_mention}", altered_mention)
        end

        text.gsub(MENTION_PLACEHOLDER, '@')
      end

      def pluck_mentions_from_text(text)
        gitlab_like_mentions = text.scan(GITLAB_MENTIONS_REGEX)
        bitbucket_mentions = if Feature.enabled?(:bitbucket_cloud_convert_mentions_to_users, project_creator)
                               text.scan(BITBUCKET_MENTIONS_REGEX)
                             else
                               []
                             end

        (gitlab_like_mentions + bitbucket_mentions).flatten
      end
    end
  end
end
