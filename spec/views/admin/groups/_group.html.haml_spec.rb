# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'admin/groups/_group', feature_category: :system_access do
  let(:group) { build(:group) }

  before do
    assign(:group, group)
    allow(group).to receive(:storage_size)
  end

  context 'for Pending Deletion badge' do
    it 'does not render the badge when group is not marked for deletion' do
      allow(group).to receive(:marked_for_deletion?).and_return(false)

      render 'admin/groups/group', group: group

      expect(rendered).not_to have_content('Pending deletion')
    end

    it 'renders the badge when group is marked for deletion' do
      allow(group).to receive(:marked_for_deletion?).and_return(true)

      render 'admin/groups/group', group: group

      expect(rendered).to have_content('Pending deletion')
    end
  end
end
