# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'User deletes snippet', :js, feature_category: :source_code_management do
  let(:user) { create(:user) }
  let(:content) { 'puts "test"' }
  let(:snippet) { create(:personal_snippet, :repository, :public, content: content, author: user) }

  before do
    sign_in(user)

    visit snippet_path(snippet)
  end

  it 'deletes the snippet' do
    expect(page).to have_content(snippet.title)

    find_by_testid('snippets-more-actions-dropdown-toggle').click

    page.within(find_by_testid('snippets-more-actions-dropdown')) do
      find_by_testid('delete-action').click
    end

    find_by_testid('delete-snippet-button').click

    wait_for_requests

    expect(page).not_to have_content(snippet.title)
  end
end
