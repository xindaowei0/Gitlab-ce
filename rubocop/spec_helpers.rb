module RuboCop
  module SpecHelpers
    SPEC_HELPERS = %w[fast_spec_helper.rb rails_helper.rb spec_helper.rb].freeze

    # Returns true if the given node originated from the spec directory.
    def in_spec?(node)
      path = node.location.expression.source_buffer.name
      pwd = RuboCop::PathUtil.pwd

      !SPEC_HELPERS.include?(File.basename(path)) &&
        path.start_with?(File.join(pwd, 'spec'), File.join(pwd, 'ee', 'spec'))
    end
  end
end
