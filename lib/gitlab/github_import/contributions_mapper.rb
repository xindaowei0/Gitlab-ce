# frozen_string_literal: true

module Gitlab
  module GithubImport
    class ContributionsMapper
      attr_reader :project

      # project - An instance of `Project`
      def initialize(project)
        @project = project
      end

      def user_mapper
        ::Gitlab::Import::SourceUserMapper.new(
          namespace: project.root_ancestor,
          source_hostname: URI.parse(project.import_url),
          import_type: ::Import::SOURCE_GITHUB.to_s
        )
      end
    end
  end
end
