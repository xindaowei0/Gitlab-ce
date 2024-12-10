# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Sidebars::Admin::Menus::AdminOverviewMenu, feature_category: :navigation do
  let(:user) { build_stubbed(:user, :admin) }
  let(:context) { Sidebars::Context.new(current_user: user, container: nil) }

  it_behaves_like 'Admin menu',
    link: '/admin',
    title: s_('Admin|Overview'),
    icon: 'overview'

  it_behaves_like 'Admin menu with sub menus'

  it_behaves_like 'Admin menu with extra container html options',
    extra_container_html_options: { testid: 'admin-overview-submenu-content' }

  context 'with a regular user' do
    subject(:admin_overview_menu) { described_class.new(context) }

    let(:user) { build_stubbed(:user) }

    context 'when user can access admin area' do
      before do
        allow(user).to receive(:can?).with(:access_admin_area).and_return(true)
        allow(user).to receive(:can_admin_all_resources?).and_return(false)
      end

      it 'renders' do
        expect(admin_overview_menu.render?).to be(true)
      end
    end

    context 'when user can not access admin area' do
      before do
        allow(user).to receive(:can?).with(:access_admin_area).and_return(false)
        allow(user).to receive(:can_admin_all_resources?).and_return(false)
      end

      it 'does not render' do
        expect(admin_overview_menu.render?).to be(false)
      end
    end
  end

  describe 'Menu items' do
    subject { described_class.new(context).renderable_items.index { |e| e.item_id == item_id } }

    describe 'Organizations' do
      let(:item_id) { :organizations }

      context 'when ui_for_organizations feature flag is enabled' do
        it { is_expected.not_to be_nil }
      end

      context 'when ui_for_organizations feature flag is disabled' do
        before do
          stub_feature_flags(ui_for_organizations: false)
        end

        it { is_expected.to be_nil }
      end
    end
  end
end
