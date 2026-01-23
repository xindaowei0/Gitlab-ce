# frozen_string_literal: true

module WorkItems
  class TypeEntity < Grape::Entity
    expose :name
    # rubocop:disable Style/SymbolProc -- Symbol proc syntax doesn't work with Grape::Entity
    expose :value do |type|
      type.id
    end
    expose :label do |type|
      type.name
    end
    # rubocop:enable Style/SymbolProc
  end
end
