# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Sidebars::UserProfile::Panel, feature_category: :navigation do
  legacy_menu_classes = [
    Sidebars::UserProfile::Menus::ActivityMenu,
    Sidebars::UserProfile::Menus::GroupsMenu,
    Sidebars::UserProfile::Menus::ContributedProjectsMenu,
    Sidebars::UserProfile::Menus::PersonalProjectsMenu,
    Sidebars::UserProfile::Menus::StarredProjectsMenu,
    Sidebars::UserProfile::Menus::SnippetsMenu,
    Sidebars::UserProfile::Menus::FollowersMenu,
    Sidebars::UserProfile::Menus::FollowingMenu
  ]

  let(:current_user) { build_stubbed(:user) }
  let(:user) { build_stubbed(:user) }

  let(:context) { Sidebars::Context.new(current_user: current_user, container: user) }

  subject { described_class.new(context) }

  it_behaves_like 'a panel with uniquely identifiable menu items'
  it_behaves_like 'a panel instantiable by the anonymous user'

  describe '#aria_label' do
    specify { expect(subject.aria_label).to eq(s_('UserProfile|User profile navigation')) }
  end

  describe '#super_sidebar_context_header' do
    context 'when menus are available' do
      it 'returns Profile header' do
        expect(subject.super_sidebar_context_header).to eq(_('Profile'))
      end
    end

    context 'when menus are empty and user is logged in' do
      before do
        allow(subject).to receive(:renderable_menus).and_return([])
      end

      it 'returns nil to hide header' do
        expect(subject.super_sidebar_context_header).to be_nil
      end
    end

    context 'when menus are empty and user is not logged in' do
      let(:current_user) { nil }

      before do
        allow(subject).to receive(:renderable_menus).and_return([])
      end

      it 'returns Profile header' do
        expect(subject.super_sidebar_context_header).to eq(_('Profile'))
      end
    end
  end

  describe '#render?' do
    context 'when current_user is present' do
      it 'always returns true to prevent Your Work fallback' do
        expect(subject.render?).to be true
      end
    end

    context 'when current_user is nil' do
      let(:current_user) { nil }

      it 'uses default behavior' do
        allow(subject).to receive(:renderable_menus).and_return([])
        expect(subject.render?).to be false
      end
    end
  end

  describe '#renderable_menus' do
    context 'when viewing accessible profile' do
      it 'returns available menus' do
        expect(subject.renderable_menus).not_to be_empty
      end
    end

    context 'when viewing private profile as logged-in user' do
      # rubocop:disable RSpec/FactoryBot/AvoidCreate -- Need real DB object for permission system
      let(:user) { create(:user, private_profile: true) }
      # rubocop:enable RSpec/FactoryBot/AvoidCreate

      it 'returns empty array to show empty sidebar' do
        expect(subject.renderable_menus).to eq([])
      end
    end

    context 'when viewing blocked user as logged-in user' do
      # rubocop:disable RSpec/FactoryBot/AvoidCreate -- Need real DB object for permission system
      let(:user) { create(:user, :blocked) }
      # rubocop:enable RSpec/FactoryBot/AvoidCreate

      it 'returns empty array to show empty sidebar' do
        expect(subject.renderable_menus).to eq([])
      end
    end

    context 'when viewing private profile as anonymous user' do
      let(:current_user) { nil }
      # rubocop:disable RSpec/FactoryBot/AvoidCreate -- Need real DB object for permission system
      let(:user) { create(:user, private_profile: true) }
      # rubocop:enable RSpec/FactoryBot/AvoidCreate

      it 'returns empty array' do
        expect(subject.renderable_menus).to eq([])
      end
    end
  end

  it 'does not add legacy menu items' do
    menu_classes = subject.renderable_menus.map(&:class)

    expect(menu_classes).not_to include(*legacy_menu_classes)
  end

  context 'when profile_tabs_vue feature is disabled' do
    before do
      stub_feature_flags(profile_tabs_vue: false)
    end

    it 'add legacy menu items' do
      menu_classes = subject.renderable_menus.map(&:class)

      expect(menu_classes).to include(*legacy_menu_classes)
    end
  end
end
