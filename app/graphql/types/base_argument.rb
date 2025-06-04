# frozen_string_literal: true

module Types
  class BaseArgument < GraphQL::Schema::Argument
    include Gitlab::Graphql::Deprecations

    attr_reader :deprecation, :doc_reference

    def initialize(*args, **kwargs, &block)
      @doc_reference = kwargs.delete(:see)
      @deprecation = gitlab_deprecation(kwargs) if kwargs.key?(:deprecated) || kwargs.key?(:experiment)

      super(*args, **kwargs, &block)

      update_deprecation_description
    end
  end
end
