# frozen_string_literal: true

require 'rubocop/cop/rspec/base'
require 'rubocop/cop/rspec/mixin/top_level_group'

module RuboCop
  module Cop
    module Gitlab
      module RSpec
        # Checks EE spec files for misplaced EE spec files
        # in ee/spec/ (but not in ee/spec/*/ee/) should have matching application files
        #
        # @example
        #   # bad
        #   ee/spec/models/my_model_spec.rb      # Prepended module ee/app/models/ee/my_model.rb
        #
        #   # good
        #   ee/spec/models/my_model_spec.rb      # With matching ee/app/models/my_model.rb
        #   ee/spec/models/ee/my_model_spec.rb   # EE extension specs don't can have added functionality
        #                                          without a matching application file
        #
        class MisplacedEeSpecFile < RuboCop::Cop::RSpec::Base
          include RuboCop::Cop::RSpec::TopLevelGroup

          MSG = 'Misplaced EE spec file. Expected matching application file `%<path>s`. ' \
            'This spec should be moved to `%<suggested_spec_path>s` since it tests an EE extension.'

          def on_top_level_group(node)
            path = file_path_for_node(node.send_node).sub(%r{\A#{rails_root}/}, '')

            expected_app_path = find_matching_application_path(path)

            return if expected_app_path && File.exist?(File.join(rails_root, expected_app_path))

            suggested_spec_path = find_suggested_spec_path(path)
            add_offense(
              node.send_node, message: format(MSG, path: expected_app_path, suggested_spec_path: suggested_spec_path)
            )
          end

          private

          def find_matching_application_path(spec_path)
            # Extract the relevant part of the path after ee/spec/
            match = spec_path.match('(ee/spec/([^/]+))/(.+)')

            return unless match

            spec_type = match[2]
            file_path = match[3].sub('_spec.rb', '.rb')

            # Special case for lib specs
            return "ee/lib/#{file_path}" if spec_type == 'lib'

            # For all other types, use ee/app/
            "ee/app/#{spec_type}/#{file_path}"
          end

          def find_suggested_spec_path(spec_path)
            match = spec_path.match('(ee/spec/([^/]+))/(.+)')
            return spec_path unless match

            spec_type = match[2]
            file_name = match[3]

            "ee/spec/#{spec_type}/ee/#{file_name}"
          end

          def file_path_for_node(node)
            node.source_range.source_buffer.name
          end

          def rails_root
            File.expand_path('../../../..', __dir__)
          end
        end
      end
    end
  end
end
