# frozen_string_literal: true

module SearchHelpers
  def select_filter(name)
    find(:xpath, "//ul[contains(@class, 'search-filter')]//a[contains(.,'#{name}')]").click
  end

  def max_limited_count
    "#{Gitlab::SearchResults::COUNT_LIMIT - 1}+"
  end
end
