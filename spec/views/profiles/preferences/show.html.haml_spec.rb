# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'profiles/preferences/show' do
  using RSpec::Parameterized::TableSyntax

  let_it_be(:user) { create_default(:user) }

  before do
    assign(:user, user)
    allow(controller).to receive(:current_user).and_return(user)
    stub_feature_flags(ai_model_switching: false)
  end

  context 'appearance' do
    before do
      render
    end

    it 'has an id for anchoring' do
      expect(rendered).to have_css('#appearance')
    end
  end

  context 'navigation theme' do
    before do
      render
    end

    it 'has an id for anchoring' do
      expect(rendered).to have_css('#navigation-theme')
    end
  end

  context 'syntax highlighting theme' do
    before do
      render
    end

    it 'has an id for anchoring' do
      expect(rendered).to have_css('#syntax-highlighting-theme')
    end
  end

  context 'behavior' do
    before do
      render
    end

    it 'has option for Render whitespace characters in the Web IDE' do
      expect(rendered).to have_unchecked_field('Render whitespace characters in the Web IDE')
    end

    it 'has an id for anchoring' do
      expect(rendered).to have_css('#behavior')
    end

    context 'when `ai_model_switching` feature flag is disabled' do
      it 'does not have a default Duo group input' do
        expect(rendered).not_to have_field _('Default GitLab Duo namespace')
      end
    end

    context 'when `ai_model_switching` FF is enabled' do
      before do
        stub_feature_flags(ai_model_switching: true)
      end

      context 'when user does not have any Duo namespace assignments' do
        before do
          allow(view).to receive(:user_duo_namespace_assignment_options).and_return([])
        end

        it 'does not have a default Duo group input' do
          render

          expect(rendered).not_to have_field _('Default GitLab Duo namespace')
        end
      end

      context 'when user has 1 or more Duo namespace assignments' do
        before do
          user_duo_namespace_assignments = [['Namespace 1', 1], ['Namespace 2', 2]]
          allow(view).to receive(:user_duo_namespace_assignment_options).and_return(user_duo_namespace_assignments)
        end

        it 'has a default Duo group input' do
          render

          expect(rendered).to have_field _('Default GitLab Duo namespace')
        end
      end
    end

    it 'has helpful homepage setup guidance' do
      expect(rendered).to have_selector('[data-label="Homepage"]')
      expect(rendered).to have_selector("[data-description=" \
                                        "'Choose what content you want to see by default on your homepage.']")
    end
  end

  context 'localization' do
    before do
      render
    end

    it 'has an id for anchoring' do
      expect(rendered).to have_css('#localization')
    end
  end
end
