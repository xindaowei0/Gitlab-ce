# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Layouts::EmptyResultComponent, type: :component, feature_category: :shared do
  it 'renders search empty result' do
    render_inline described_class.new(type: 'search')

    expect(page).to have_css('.gl-empty-state', text: 'No results found')
    expect(page).to have_css('.gl-empty-state', text: 'Edit your search and try again')
  end

  it 'renders filter empty result' do
    render_inline described_class.new(type: 'filter')

    expect(page).to have_css('.gl-empty-state', text: 'Sorry, your filter produced no results')
    expect(page).to have_css('.gl-empty-state', text: 'To widen your search, change or remove filters above')
  end
end
