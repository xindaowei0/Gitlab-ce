# frozen_string_literal: true

require 'rubocop-rspec'

module RuboCop
  module Cop
    module Gitlab
      module Ai::Context::Dependencies::ConfigFiles
        class OrderConstants < RuboCop::Cop::Base
          MSG = 'Order lock files by language (alaphabetically), then by precedence. Lock files should appear first before their non-lock file counterparts.'

          def on_send
            # TODO
          end
        end
      end
    end
  end
end