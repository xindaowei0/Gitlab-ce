# frozen_string_literal: true

module Gitlab
  module Git
    module Rugged
      module Ref
        def self.dereference_object(object)
          object = object.target while object.is_a?(::Rugged::Tag::Annotation)

          object
        end
      end
    end
  end
end
