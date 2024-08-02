# frozen_string_literal: true

module Snippets
  # Single source of truth for determing Snippet type from params.
  # Use this in Service classes or other places where the Snippet has not yet
  # been created to determine the type.
  class DetermineTypeFromParams
    attr_reader :params

    def initialize(params: {})
      @params = params
    end

    def execute
      return Snippet if params[:project]

      PersonalSnippet
    end
  end
end
