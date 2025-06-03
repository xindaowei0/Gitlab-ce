# frozen_string_literal: true

module Features
  module AccessTokenHelpers
    # Feature flag off
    def active_access_tokens
      find_by_testid('active-tokens')
    end

    def created_access_token
      within_testid('access-token-section') do
        find_by_testid('toggle-visibility-button').click
        find_field('new-access-token').value
      end
    end

    def active_access_tokens_counter
      find_by_testid('active-token-count')
    end

    # Feature flag on
    def new_access_token
      within_testid('new-access-token') do
        find_by_testid('toggle-visibility-button').click
        find_field('access-token-field').value
      end
    end

    def access_token_table
      find_by_testid('access-token-table')
    end

    def active_access_tokens_count
      find_by_testid('active-tokens-count')
    end

    def last_used_ip
      find_by_testid('field-last-used')
    end

    def access_token_options
      find_by_testid('access-token-options')
    end
  end
end
