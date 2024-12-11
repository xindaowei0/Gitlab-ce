# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'New feature test with Playwright', :playwright do
  base_url = 'http://127.0.0.1:3001'
  let_it_be(:user1) { create(:user) }

  context 'first test' do
    before do
      sign_in(user1)
    end

    it "prints page info" do
      page.goto("#{base_url}/projects")

      expect(page.text_content('body')).to include('Projects')
    end
  end
end
