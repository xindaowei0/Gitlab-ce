# frozen_string_literal: true

module Gitlab
  module DataBuilder
    module Deployment
      extend self

      def build(deployment)
        {
          object_kind: 'deployment'
          # etc...
        }
      end
    end
  end
end
