# frozen_string_literal: true

require 'rubocop'

module Keeps
  module Helpers
    class FileHelper
      FROZEN_RUBY_VERSION = 3.1

      def initialize(file)
        @file = file
        @source = RuboCop::ProcessedSource.new(File.read(file), FROZEN_RUBY_VERSION)
        @rewriter = Parser::Source::TreeRewriter.new(@source.buffer)
      end

      def rewrite_content_for(method_name, content, strip_comments_from_file = false)
        method = source.ast.children[2].each_child_node(:def).find do |child|
          child.method_name == method_name.to_sym
        end

        rewriter.replace(method.loc.expression, content)

        content = strip_comments_from_file ? strip_comments : rewriter.process

        File.write(file, content)

        content
      end

      private

      attr_reader :file, :source, :rewriter

      def strip_comments
        result = []

        rewriter.process.each_line.with_index do |line, index|
          result << line unless index > 0 && line.lstrip.start_with?('#')
        end

        result.each_with_index do |line, index|
          result[index] = nil if line == "\n" && result[index + 1] == "\n"
        end

        result.join
      end
    end
  end
end
