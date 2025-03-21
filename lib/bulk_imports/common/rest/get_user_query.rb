# frozen_string_literal: true

module BulkImports # rubocop:disable Gitlab/BoundedContexts -- legacy use
  module Common
    module Rest
      module GetUserQuery
        extend self

        def to_h(context)
          {
            resource: ['users', context.extra[:user_id]].join('/'),
            query: {}
          }
        end
      end
    end
  end
end
