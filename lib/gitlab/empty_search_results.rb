# frozen_string_literal: true

module Gitlab
  class EmptySearchResults < SearchResults
    # Overriding the initialize method to avoid any param
    def initialize
    end

    def objects(scope, page = nil, without_count = true)
      Kaminari.paginate_array([])
    end

    def formatted_count(scope)
      "0"
    end
  end
end
