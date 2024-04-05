# frozen_string_literal: true

module Gitlab
  module ImportExport
    module Group
      class EpicObjectBuilder < ObjectBuilder
        def find
          find_with_cache do
            find_object || build_object
          end
        end

        def build_object
          klass.new(prepare_attributes)
        end
      end
    end
  end
end
