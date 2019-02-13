# frozen_string_literal: true

module QA::Specs::Helpers
  module Quarantine
    # Skip tests in quarantine unless we explicitly focus on them.
    # Skip the entire context if a context is tagged. This avoids running before
    # blocks unnecessarily.
    # If quarantine is focussed, skip tests/contexts that have other metadata
    # unless they're also focussed. This lets us run quarantined tests in a
    # particular category without running tests in other categories.
    # E.g., if a test is tagged 'smoke' and 'quarantine', and another is tagged
    # 'ldap' and 'quarantine', if we wanted to run just quarantined smoke tests
    # using `--tag quarantine --tag smoke`, without this check we'd end up
    # running that ldap test as well.
    # We could use an exclusion filter, but this way the test report will list
    # the quarantined tests when they're not run so that we're aware of them
    def skip_or_run_quarantined_tests(metadata, filters)
      included_filters = filters_other_than_quarantine(filters)

      if filters.key?(:quarantine)
        skip("Only running tests tagged with :quarantine and any of #{included_filters}") unless quarantine_and_optional_other_tag?(metadata, included_filters)
      else
        skip('In quarantine') if metadata.key?(:quarantine)
      end
    end

    alias_method :skip_or_run_quarantined_contexts, :skip_or_run_quarantined_tests

    def filters_other_than_quarantine(filter)
      filter.reject { |key, v| key == :quarantine }
    end

    # Checks if a test has the 'quarantine' tag and other tags in the inclusion filter.
    #
    # Returns true if
    # - the metadata includes the quarantine tag
    #   - and the metadata and inclusion filter both have any other tag
    #   - or no other tags are in the inclusion filter
    def quarantine_and_optional_other_tag?(metadata, included_filters)
      return false unless metadata.key?(:quarantine)
      return true if included_filters.empty?

      included_filters.any? { |key, v| metadata.key?(key) }
    end
  end
end