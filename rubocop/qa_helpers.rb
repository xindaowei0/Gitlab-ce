# frozen_string_literal: true

module RuboCop
  # Module containing helper methods for writing QA cops.
  module QAHelpers
    # Returns true if the given node originated from the qa/ directory.
    def in_qa_file?(node)
      path = node.location.expression.source_buffer.name

      path.start_with?(File.join(Dir.pwd, 'qa'))
    end

    # Returns true if the given node originated from an end-to-end test.
    def in_end_to_end_test?(node)
      source = node.location.expression.source_buffer.name
      source.start_with?(File.join(Dir.pwd, 'qa/qa/specs/features'))
    end
  end
end
