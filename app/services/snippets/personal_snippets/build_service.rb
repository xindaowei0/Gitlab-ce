# frozen_string_literal: true

module Snippets
  module PersonalSnippets
    class BuildService < Snippets::BaseService
      def execute
        @snippet = PersonalSnippet.new(
          build_params
        )
        ServiceResponse.success(payload: { snippet: @snippet })
      end

      # Consider moving this to Snippets::BaseService since that's where
      # snippet_actions lives and both personal and project will need this.
      def build_params
        return params if snippet_actions.empty?

        params.merge(
          content: snippet_actions[0].content,
          file_name: snippet_actions[0].file_path
        )
      end
    end
  end
end
