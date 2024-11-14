# frozen_string_literal: true

module RenderedHtml
  def rendered_html(node = rendered)
    if ::Gitlab.next_rails?
      Capybara::Node::Simple.new(node.html)
    else
      Capybara::Node::Simple.new(node)
    end
  end
end
