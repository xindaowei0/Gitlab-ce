# frozen_string_literal: true

module BulkImports # rubocop:disable Gitlab/BoundedContexts -- legacy use
  module Common
    module Rest
      module GetProjectQuery
        extend self

        def to_h(context)
          {
            resource: ['projects', context.entity.encoded_source_full_path].join('/'),
            query: {}
          }
        end
      end
    end
  end
end
