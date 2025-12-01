# frozen_string_literal: true

module WorkItems
  module TypeInterface
    extend ActiveSupport::Concern

    included do
      # This makes the module part of the inheritance chain
      # so GlobalIDType checks will pass for both SystemDefined::Type and Custom::Type
    end
  end
end
