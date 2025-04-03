# frozen_string_literal: true

RSpec.shared_examples 'namespace Usage Quotas > Storage tab' do
  RSpec.shared_examples 'storage tab is displayed' do
    it 'displays the overview cards' do
      expect(find_by_testid('overview-subtitle')).to have_text('Namespace overview')
    end

    it 'displays the namespace overview card' do
      within_testid 'namespace-usage-total-content' do
        expect(page).to have_text(namespace_storage_size_used_text)
      end
    end
  end

  context 'when directly accessed via a url' do
    before do
      visit storage_tab_url
    end

    it_behaves_like 'storage tab is displayed'
  end

  context 'when switched to from another tab' do
    before do
      visit other_tab_url
      click_link 'Storage'
    end

    it_behaves_like 'storage tab is displayed'
  end
end
