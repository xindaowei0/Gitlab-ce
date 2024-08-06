# frozen_string_literal: true

module Gitlab
  module Ci
    module Reports
      module Sbom
        class License
          attr_reader :id, :name

          def initialize(id: nil, name: nil)
            @id = id
            @name = name
          end
        end
      end
    end
  end
end
