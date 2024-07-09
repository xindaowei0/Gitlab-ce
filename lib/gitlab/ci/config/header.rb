# frozen_string_literal: true

module Gitlab
  module Ci
    class Config
      class Header
        def initialize(header)
          @header = header
          @errors = validator.validate(header)
        end

        def valid?
          errors.none?
        end

        def errors
          @errors.map do |error|
            if error['schema_pointer'] == '/additionalProperties'
              keyword = error['data_pointer'][1..]
              invalid_keys = error['data'].keys

              "`#{keyword}` given invalid keys `#{invalid_keys.join(', ')}`"
            else
              error['error']
            end
          end
        end

        def inputs_value
          header.dig(:spec, :inputs)
        end

        private

        attr_reader :header

        def validator
          JSONSchemer.schema(
            Pathname.new(schema_dir).join('header.json')
          )
        end

        def schema_dir
          Rails.root.join('lib/gitlab/ci/config/schemas')
        end
      end
    end
  end
end
