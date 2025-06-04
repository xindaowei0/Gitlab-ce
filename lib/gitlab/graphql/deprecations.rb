# frozen_string_literal: true

# Concern for handling GraphQL deprecations.
# https://docs.gitlab.com/ee/development/api_graphql_styleguide.html#deprecating-schema-items
module Gitlab
  module Graphql
    module Deprecations
      extend ActiveSupport::Concern

      def visible?(_ctx)
        true
      end

      private

      # Set deprecation, mutate the arguments
      def gitlab_deprecation(kwargs)
        if kwargs[:deprecation_reason].present?
          raise ArgumentError, <<~ERROR
            Use `deprecated` property instead of `deprecation_reason`. See
            #{Rails.application.routes.url_helpers.help_page_url('development/api_graphql_styleguide.md', anchor: 'deprecating-schema-items')}
          ERROR
        end

        # GitLab allows items to be marked as "experiment", which leverages GraphQL deprecations.
        deprecation_args = kwargs.extract!(:experiment, :deprecated)

        deprecation = Deprecation.parse(**deprecation_args)
        return unless deprecation

        unless deprecation.valid?
          raise ArgumentError, "Bad deprecation. #{deprecation.errors.full_messages.to_sentence}"
        end

        kwargs[:deprecation_reason] = deprecation.deprecation_reason
        deprecation
      end

      def update_deprecation_description
        return if deprecation.nil?

        description(deprecation.edit_description(description))
      end
    end
  end
end
