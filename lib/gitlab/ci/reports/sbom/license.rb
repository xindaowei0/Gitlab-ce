# frozen_string_literal: true

module Gitlab
  module Ci
    module Reports
      module Sbom
        class License
          attr_reader :id, :name, :url

          def initialize(id:, name:, url:)
            @id = id
            @name = name
            @url = url
          end
        end
      end
    end
  end
end
