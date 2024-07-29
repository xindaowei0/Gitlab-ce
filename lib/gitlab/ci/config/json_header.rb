# frozen_string_literal: true

module Gitlab
  module Ci
    class Config
      class JsonHeader
        def initialize(header, validator)
          @header = header
          @errors = validator.validate(header)
        end

        def valid?
          errors.none?
        end

        def errors
          @errors.pluck('error') # rubocop:disable CodeReuse/ActiveRecord -- incorrect detection
        end

        def inputs_value
          header.dig(:spec, :inputs)
        end

        private

        attr_reader :header

        # def validator
        #   JSONSchemer.schema(
        #     Pathname.new(schema_dir).join('header.json')
        #   )
        # end

        # def schema_dir
        #   Rails.root.join('lib/gitlab/ci/config/schemas')
        # end
      end
    end
  end
end

