# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'shared/_broadcast_notification.html.haml', feature_category: :onboarding do
  describe 'render' do
    before do
      allow(view).to receive(:current_user).and_return(current_user)
      allow(view).to receive(:message).and_return(build(:broadcast_message, dismissable: true,
        broadcast_type: 'notification'))
    end

    describe 'when user is authenticated' do
      let(:current_user) { build(:user) }

      it 'adds dismissal path' do
        render 'shared/broadcast_notification'

        expect(rendered).to have_css("[data-dismissal-path='#{broadcast_message_dismissals_path}']")
      end
    end

    describe 'when user is not authenticated' do
      let(:current_user) { nil }

      it 'does not add dismissal path' do
        render 'shared/broadcast_notification'

        expect(rendered).not_to have_css('[data-dismissal-path]')
      end
    end
  end
end
