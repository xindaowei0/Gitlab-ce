# frozen_string_literal: true

module ActiveContext
  module Databases
    module Concerns
      module Client
        attr_reader :options

        def prefix
          options[:prefix] || 'gitlab'
        end

        def search(_)
          raise NotImplementedError
        end
      end
    end
  end
end
