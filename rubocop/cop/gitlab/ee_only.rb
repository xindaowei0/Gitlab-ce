# frozen_string_literal: true

module RuboCop
  module Cop
    module Gitlab
      class EeOnly < RuboCop::Cop::Base
        MSG = <<~TEXT
          This area is meant for extending CE functionality with modules.
          It is likely this file should be moved up one level. Please read this
          for the rationale behind it:

          https://docs.gitlab.com/ee/development/ee_features.html#extend-ce-features-with-ee-backend-code
        TEXT

        def on_class(node)
          add_offense(node)
        end
      end
    end
  end
end
