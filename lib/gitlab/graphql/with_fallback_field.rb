# frozen_string_literal: true

# Overrides methods in https://github.com/rmosolgo/graphql-ruby/blob/v2.3.17/lib/graphql/schema/member/has_fields.rb#L100C37-L130
# to prevent missing field errors during a rolling deploy.
# See https://graphql-ruby.org/schema/dynamic_types.html#using-fieldscontext-and-get_fieldname-context

module Gitlab
  module Graphql
    module WithFallbackField
      extend ActiveSupport::Concern

      class_methods do
        def fields(context = GraphQL::Query::NullContext.instance)
          super.tap do |all_fields|
            all_fields.default_proc = ->(hash, key) do
              hash[key] = fallback_field(name: key) if fallback?(key, context)
            end
          end
        end

        def get_field(field_name, context = GraphQL::Query::NullContext.instance)
          real_field = super

          if real_field.nil? && fallback?(field_name, context)
            fallback_field(name: field_name)
          else
            real_field
          end
        end

        def fallback_field(name:)
          GraphQL::Schema::Field.new(
            owner: self,
            name: name,
            type: GraphQL::Types::Boolean, # can be anything, since it will resolve to nil
            fallback_value: nil
          )
        end

        private

        # Only fallback in production when the request comes from our frontend application
        # We also exclude GraphQL Explorer because queries there are manually created by the user
        # and we want to show an error when the field is missing
        def fallback?(field_name, context)
          return false unless Rails.env.production?
          return false if field_name.start_with?('__') # don't fallback for introspection fields

          referer = context[:request]&.referer

          return false if referer.nil? || !referer.start_with?(Gitlab.config.gitlab.url)

          !URI(referer).path.end_with?('/-/graphql-explorer')
        end
      end
    end
  end
end
