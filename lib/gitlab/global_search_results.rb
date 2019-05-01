# frozen_string_literal: true

module Gitlab
  class GlobalSearchResults < SearchResults
    private

    def issuable_params
      super.merge(attempt_global_search_optimizations: false)
    end
  end
end
