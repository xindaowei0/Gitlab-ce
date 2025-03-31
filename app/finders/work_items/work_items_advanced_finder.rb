# frozen_string_literal: true

module WorkItems
  class WorkItemsAdvancedFinder
    include Search::AdvancedFinder::Finder
    extend ::Gitlab::Utils::Override

    override :legacy_finder
    def legacy_finder
      WorkItems::WorkItemsFinder
    end
  end
end

WorkItems::WorkItemsAdvancedFinder.prepend_mod
