# frozen_string_literal: true

require 'kramdown'

module RuboCop
  module Cop
    module HelpPagePath
      # Ensure that `help_page_path` links to existing documentation.
      #
      # @example
      #
      #   # bad
      #   help_page_path('this/file/does/not/exist')
      #   help_page_path('this/file/exists#but-not-this-anchor')
      #   help_page_path('this/file/exists', anchor: 'but-not-this-anchor')

      #   # good
      #   help_page_path('this/file/exists')
      #   help_page_path('this/file/exists#and-this-anchor-too')
      #   help_page_path('this/file/exists', anchor: 'and-this-anchor-too')
      class EnsureValidLinks < RuboCop::Cop::Base
        MSG_PATH_NOT_A_STRING = '`help_page_path`\'s first argument must be passed as a string ' \
          'so that Rubocop can ensure the linked file exists.'
        MSG_FILE_NOT_FOUND = 'This file does not exist: `%{file_path}`.'
        MSG_ANCHOR_NOT_A_STRING = '`help_page_path`\'s `anchor` argument must be passed as a string ' \
          'so that Rubocop can ensure it exists within the linked file.'
        MSG_ANCHOR_NOT_FOUND = 'The anchor `#%{anchor}` was not found in `%{file_path}`.'

        def_node_matcher :help_page_path?, <<~PATTERN
          (send _ :help_page_path ...)
        PATTERN

        def on_send(node)
          return unless help_page_path?(node)

          if node.arguments.first.type != :str
            add_offense(node, message: MSG_PATH_NOT_A_STRING)
            return
          end

          docs_file_path = get_docs_file_path(node.arguments.first.value)

          unless File.exist?(docs_file_path)
            add_offense(node, message: format(MSG_FILE_NOT_FOUND, file_path: docs_file_path))
            return
          end

          anchor = get_anchor(node)

          return unless anchor

          anchors = get_anchors_in_markdown(docs_file_path)

          return if anchors.include?(anchor)

          add_offense(node, message: format(MSG_ANCHOR_NOT_FOUND, anchor: anchor, file_path: docs_file_path))
        end

        private

        def get_docs_file_path(path_arg)
          docs_path = path_arg
            .gsub(%r{#.*$}, '') # Remove the anchor if any
            .gsub(%r{\.(html|md)$}, '') # Remove the file extension if any
          docs_file_path = File.absolute_path(File.join(__dir__, '../../../doc', docs_path))

          File.exist?("#{docs_file_path}.md") ? "#{docs_file_path}.md" : File.join(docs_file_path, 'index.md')
        end

        def get_anchor(node)
          return node.arguments.first.value.match(/#(.+)$/)&.[](1) if node.arguments.length === 1

          hash_arg = node.arguments.find { |arg| arg.type == :hash }

          return unless hash_arg

          anchor_pair = hash_arg.pairs.find { |pair| pair.key.value == :anchor }

          return unless anchor_pair

          if anchor_pair.value.type != :str
            add_offense(node, message: MSG_ANCHOR_NOT_A_STRING)
            return
          end

          anchor_pair.value.value
        end

        def get_anchors_in_markdown(docs_file_path)
          docs_content = File.read(docs_file_path)
          html = ::Kramdown::Document.new("#{docs_content}\n* TOC\n{:toc}", { auto_ids: true }).to_html
          html.match(%r{<ul>(.*)</ul>\n}m)&.[](1)&.scan(/href="#([^"]+)"/)&.flatten || []
        end
      end
    end
  end
end
