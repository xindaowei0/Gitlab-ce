# frozen_string_literal: true

module Types
  module AwardEmojis
    class AwardEmojiType < BaseObject
      graphql_name 'AwardEmoji'
      description 'An emoji awarded by a user'

      authorize :read_emoji

      # present_using AwardEmojiPresenter

      field :name,
        GraphQL::Types::String,
        null: false,
        description: 'Emoji name.'

      field :description,
        GraphQL::Types::String,
        null: false,
        description: 'Emoji description.'

      field :unicode,
        GraphQL::Types::String,
        null: false,
        description: 'Emoji in Unicode.'

      field :emoji,
        GraphQL::Types::String,
        null: false,
        description: 'Emoji as an icon.'

      field :unicode_version,
        GraphQL::Types::String,
        null: false,
        description: 'Unicode version for the emoji.'

      field :user,
        Types::UserType,
        null: false,
        description: 'User who awarded the emoji.'

      def user
        Gitlab::Graphql::Loaders::BatchModelLoader.new(User, object.user_id).find
      end

      def description
        as_emoji&.description
      end

      def unicode
        as_emoji&.hex
      end

      def emoji
        as_emoji&.codepoints
      end

      def unicode_version
        as_emoji&.unicode_version
      end

      private

      def as_emoji
        @emoji ||= TanukiEmoji.find_by_alpha_code(award_emoji.name)
      end
    end
  end
end
