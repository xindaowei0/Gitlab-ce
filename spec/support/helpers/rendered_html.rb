# frozen_string_literal: true

module RenderedHtml
  def rendered_html
    if NextRails.next?
      Capybara::Node::Simple.new(rendered.html)
    else
      Capybara::Node::Simple.new(rendered)
    end
  end
end
