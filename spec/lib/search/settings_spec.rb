# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Search::Settings, feature_category: :global_search, type: :feature do
  let(:project) { create(:project) }
  let(:user) { project.first_owner }
  let(:settings) { described_class.for_project(project) }

  before do
    sign_in(user)
    visit project_path(project)
  end

  it 'has only valid settings sections' do
    current_href = nil
    settings.each do |setting|
      # This speeds up the spec by not repeatedly visiting the same page.
      if current_href != remove_anchor_from_url(setting[:href])
        visit setting[:href]
        current_href = remove_anchor_from_url(setting[:href])
      end

      expect(page).to have_content setting[:text]
      expect(page).to have_css "##{URI.parse(setting[:href]).fragment}"
    end
  end

  def remove_anchor_from_url(url)
    uri = URI.parse(url)
    uri.fragment = nil
    uri.to_s
  end
end
