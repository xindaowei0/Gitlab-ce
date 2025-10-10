# frozen_string_literal: true

module Gitlab
  module Ci
    module Parsers
      module Sbom
        module License
          class Common
            def self.parse(data)
              new(data).parse
            end

            def initialize(data)
              @data = data
            end

            def parse
              license = data['license']
              return unless license && license['id'].present?

              parsed_license(license)
            end

            private

            attr_reader :data

            def parsed_license(license)
              ::Gitlab::Ci::Reports::Sbom::License.new(
                spdx_identifier: license['id'],
                name: license['name'],
                url: license['url']
              )
            end
          end
        end
      end
    end
  end
end
