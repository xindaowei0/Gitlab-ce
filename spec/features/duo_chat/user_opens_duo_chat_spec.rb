# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'Duo Chat > User opens Duo Chat', :js, :saas, feature_category: :duo_chat do
  let(:user) { create(:user) }
  let(:group) { create(:group_with_plan, :public, plan: :ultimate_plan) }
  let(:project) { create(:project, :public, group: group) }

  before do
    group.add_developer(user)

    allow(user).to receive(:allowed_to_use?).and_return(true)
    allow(user).to receive(:can?).and_call_original

    sign_in(user)
  end

  describe 'opening Duo Chat' do
    before do
      visit project_path(project)

      # close button for the popover
      find_by_testid('close-button').click
    end

    it 'shows the Duo Chat button' do
      expect(page).to have_selector('button.js-tanuki-bot-chat-toggle')
    end

    it 'opens Duo Chat drawer when button is clicked' do
      find('button.js-tanuki-bot-chat-toggle').click
      wait_for_requests
      expect(page).to have_css('.duo-chat-container')
    end
  end

  describe 'opening Duo Chat from Troubleshoot action' do
    let!(:pipeline) do
      create(
        :ci_pipeline,
        project: project,
        user: user
      )
    end

    let!(:build) { create(:ci_build, :trace_artifact, :failed, pipeline: pipeline) }

    before do
      stub_licensed_features(ai_features: true, troubleshoot_job: true)

      visit project_job_path(project, build)
    end

    it 'opens Duo Chat with troubleshoot prompt when Troubleshoot button is clicked' do
      # Find and click the troubleshoot button
      find_by_testid('rca-duo-button').click

      wait_for_requests
      expect(page).to have_css('.duo-chat-container')

      # Check that a troubleshoot prompt was sent
      expect(page).to have_content(/troubleshoot/i)
    end
  end
end
