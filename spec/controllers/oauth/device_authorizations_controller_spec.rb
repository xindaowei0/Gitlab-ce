# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Oauth::DeviceAuthorizationsController, feature_category: :system_access do
  let(:user) { create(:user) }

  before do
    sign_in(user)
  end

  describe "GET #index" do
    render_views

    context "when requested with HTML format" do
      it "renders the 'doorkeeper/device_authorization_grant/index' template" do
        get :index, format: :html
        expect(response).to render_template("doorkeeper/device_authorization_grant/index")
        expect(response).to have_gitlab_http_status(:ok)
      end

      it "uses the 'minimal' layout" do
        get :index, format: :html
        expect(response).to render_template(layout: 'minimal')
      end
    end

    context "when requested with JSON format" do
      it "returns a no content status" do
        get :index, format: :json
        expect(response).to have_gitlab_http_status(:no_content)
      end
    end
  end
end
