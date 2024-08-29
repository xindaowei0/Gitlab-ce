# frozen_string_literal: true

module Layouts
  class EmptyResultComponentPreview < ViewComponent::Preview
    def default
      render(::Layouts::EmptyResultComponent.new)
    end
  end
end
