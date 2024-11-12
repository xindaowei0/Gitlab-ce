# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'devise/registrations/_signup_box_form', feature_category: :system_access do
  let(:display_password_requirements) { false }
  let(:minimum_password_length) { 8 }
  let(:password_length_hint) { "Minimum length is #{minimum_password_length} characters." }

  before do
    stub_devise
    allow(view).to receive(:arkose_labs_enabled?).and_return(false)
    allow(view).to receive(:url).and_return('_url_')
    allow(view).to receive(:button_text).and_return('')
    allow(view).to receive(:preregistration_tracking_label).and_return('')
    allow(view).to receive(:display_password_requirements?).and_return(display_password_requirements)
    assign(:minimum_password_length, minimum_password_length)
    stub_template 'devise/shared/_error_messages.html.haml' => ''
  end

  it 'renders the terms and password length hint' do
    render

    expect(rendered).to render_template('devise/shared/_terms_of_service_notice')
    expect(rendered).to have_content(password_length_hint)
  end

  describe 'when displaying password requirements' do
    let(:display_password_requirements) { true }

    it 'does not render password length hint' do
      render

      expect(rendered).not_to have_content(password_length_hint)
    end
  end

  def stub_devise
    allow(view).to receive(:devise_mapping).and_return(Devise.mappings[:user])
    allow(view).to receive(:resource).and_return(spy)
    allow(view).to receive(:resource_name).and_return(:user)
  end
end
