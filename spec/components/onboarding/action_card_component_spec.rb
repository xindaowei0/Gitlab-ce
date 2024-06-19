# frozen_string_literal: true

require "spec_helper"

RSpec.describe Onboarding::ActionCardComponent, type: :component, feature_category: :shared do
  before do
    render_inline described_class.new(icon: icon,
      title: title,
      description: description,
      href: href,
      variant: variant
    )
  end

  let(:icon) { 'group' }
  let(:title) { 'Create a group' }
  let(:description) { 'Groups are the best way to manage projects and members' }
  let(:href) { nil }
  let(:variant) { :default }

  describe 'default appearance' do
    it 'has icon' do
      expect(page).to have_css "svg[data-testid='group-icon']"
    end

    it 'has title' do
      expect(page).to have_css ".action-card-title"
    end

    it 'has description' do
      expect(page).to have_css ".action-card-text"
    end
  end

  describe 'variants' do
    context 'when variant is default' do
      it 'renders the card in correct variant' do
        expect(page).to have_css ".action-card-default"
      end
    end

    context 'when variant is success' do
      let(:variant) { :success }

      it 'renders the card in correct variant' do
        expect(page).to have_css ".action-card-success"
      end

      it 'renders the check-mark icon' do
        expect(page).to have_css "svg[data-testid='check-icon']"
      end
    end

    context 'when variant is promo' do
      let(:variant) { :promo }

      it 'renders the card in correct variant' do
        expect(page).to have_css ".action-card-promo"
      end
    end
  end

  context 'when link href is defined' do
    let(:href) { 'gitlab.com' }

    it 'has link' do
      expect(page).to have_css ".action-card a"
    end

    it 'has link arrow' do
      expect(page).to have_css ".action-card-arrow[data-testid='arrow-right-icon']"
    end
  end
end
