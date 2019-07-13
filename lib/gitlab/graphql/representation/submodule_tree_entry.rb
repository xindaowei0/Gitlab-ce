# frozen_string_literal: true

module Gitlab
  module Graphql
    module Representation
      class SubmoduleTreeEntry < SimpleDelegator
        class << self
          def decorate(tree)
            repository = tree.repository
            submodule_urls = repository.submodule_urls_for(tree.sha)

            tree.submodules.map do |submodule|
              self.new(submodule, submodule_urls[submodule.path], repository)
            end
          end
        end

        def initialize(submodule, submodule_url, repository)
          @submodule_url = submodule_url
          @repository = repository

          super(submodule)
        end

        def web_url
          submodule_links.first
        end

        def tree_url
          submodule_links.last
        end

        private

        def submodule_links
          @links ||= SubmoduleHelper.submodule_links_for_url(id, @submodule_url, @repository)
        end
      end
    end
  end
end
