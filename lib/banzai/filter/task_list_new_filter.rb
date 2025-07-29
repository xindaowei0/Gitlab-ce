# frozen_string_literal: true

module Banzai
  module Filter
    class TaskListNewFilter < HTML::Pipeline::Filter
      prepend Concerns::PipelineTimingCheck

      CSS = 'li.task-list-item'
      XPATH = Gitlab::Utils::Nokogiri.css_to_xpath(CSS).freeze

      def call
        doc.xpath(XPATH).each do |node|
          # node is the `li` node, and the first child will be the `input`
          stripped_source = node.children[0..(node.children.count - 1)].to_html
          text = stripped_source.partition(/<(ol|ul)/)
          source = ActionView::Base.full_sanitizer.sanitize(text[0])
          truncated_source = source.truncate(100, separator: ' ', omission: '…')
          aria_label = format(_('Check option: %{option}'), option: truncated_source)

          input_node = node.children.first
          next unless input_node.name == 'input'

          input_node['aria-label'] = CGI.escapeHTML(aria_label)
          node.prepend_child('<task-button></task-button>')

          next unless input_node['data-inapplicable']

          start_node = node.children[1]

          wrapper = Nokogiri::XML::Node.new('s', doc)
          current = start_node.next_sibling

          start_node.add_next_sibling(wrapper)

          while current
            next_node = current.next_sibling

            break if current.name == 'ol' || current.name == 'ul'

            wrapper.add_child(current)
            current = next_node
          end
        end

        doc
      end
    end
  end
end
