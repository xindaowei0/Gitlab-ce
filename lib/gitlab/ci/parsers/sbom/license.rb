# frozen_string_literal: true

module Gitlab
  module Ci
    module Parsers
      module Sbom
        class License
          def initialize(data)
            @data = data
          end

          def parse
            ::Gitlab::Ci::Reports::Sbom::License.new(
              id: data.dig('license', 'id'),
              name: data.dig('license', 'name'),
              url: data['url']
            )
          end

          private

          attr_reader :data
        end
      end
    end
  end
end
