# frozen_string_literal: true

module HamlLint
  class Linter
    class NoPlainNodes < Linter
      include LinterRegistry

      def visit_tag(node)
        if inline_plain_node?(node)
          check_inline(node)
        elsif !node.script.empty?
          check_script(node)
        else
          check(node)
        end
      end

      private

      def check(node)
        text_in_node(node).each { |string| record(node, string) }
      end

      def check_inline(node)
        text = inline_text(node)
        record(node, text) unless text.empty?
      end

      def check_script(node)
        text = inline_text(node)
        record(node, text) unless text.start_with?('=') || text.empty?
      end

      def record(node, string)
        record_lint(node, message(string))
      end

      # Removes a node's attributes and tag from the source code,
      # returning the inline text of a node.
      def inline_text(node)
        attrs = [*node.attributes_source, [:tag, "%#{node.tag_name}"]]

        text = attrs.each_with_object(node.source_code.dup) do |attr, sum|
          sum.gsub!(attr[1], '')
        end

        text.strip
      end

      def inline_plain_node?(node)
        node.children.empty? && node.script.empty?
      end

      # Returns an array of strings that are the joined text
      # of directly adjacent PlainNode siblings.
      # i.e. The text content of a node, split at each
      # non-plain node that is filtered out.
      def text_in_node(node)
        texts = node.children.map do |child|
          child.text.strip if text_node?(child)
        end

        texts.compact.map { |sentence| sentence << ' ' }
      end

      def plain_node?(node)
        node.is_a?(::HamlLint::Tree::PlainNode)
      end

      def text_node?(node)
        return false unless plain_node?(node)

        !node.text.empty?
      end

      def append_node_text(string, node)
        target = string.dup
        target << ' ' unless target.empty?
        target << node.text.strip
      end

      def message(string)
        "`#{string}` is a plain node. Please use an i18n method like `#{fixed(string)}`"
      end

      def fixed(string)
        "= _('#{string}')"
      end
    end
  end
end
