# frozen_string_literal: true

module Gitlab
  module ImportExport
    module Group
      class EpicObjectBuilder < Gitlab::ImportExport::Project::ObjectBuilder
        def create_object
          klass.new(prepare_attributes)
        end

        def prepare_attributes
          attributes
        end
      end
    end
  end
end
