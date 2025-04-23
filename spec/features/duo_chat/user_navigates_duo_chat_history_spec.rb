# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'Duo Chat > User navigates Duo Chat history', :js, :saas, feature_category: :duo_chat do
  let(:user) { create(:user) }
  let(:thread) do
    create(:ai_conversation_thread, user: user).tap do |thread|
      create(:ai_conversation_message, content: 'Chat Message', role: :user, thread: thread)
    end
  end

  let(:group) { create(:group_with_plan, :public, plan: :ultimate_plan) }
  let(:project) { create(:project, :public, group: group) }

  before do
    group.add_developer(user)

    allow(user).to receive(:allowed_to_use?).and_return(true)
    allow(user).to receive(:can?).and_call_original

    sign_in(user)

    visit project_path(project)

    # close button for the popover
    find_by_testid('close-button').click

    # Open Duo Chat
    find('button.js-tanuki-bot-chat-toggle').click
    wait_for_requests
  end

  context 'when Chat History button is clicked' do
    it 'opens chat history list' do
      # Click on the chat history button (Back button)
      find_by_testid("chat-back-button").click
      wait_for_requests

      # Verify the list is displayed
      expect(page).to have_css('[data-testid="chat-threads-thread-box"]')
      expect(page).to have_content('Chat Message')
    end
  end

  context 'when existing Chat is clicked from the list' do
    it 'opens the chat' do
      # First open chat history
      find_by_testid('chat-back-button').click
      wait_for_requests

      find_by_testid('chat-threads-thread-box').click
      wait_for_requests

      # Verify the thread opens
      expect(page).to have_css('[data-testid="chat-subtitle"]', text: 'Chat Message')
    end
  end

  context 'when New Chat button is clicked from the list' do
    it 'creates a new chat' do
      # First open chat history
      find_by_testid('chat-back-button').click
      wait_for_requests

      # Click on the new chat button in the list
      find_by_testid('chat-new-button').click
      wait_for_requests

      # Verify a new chat is opened
      expect(page).to have_css('[data-testid="gl-duo-chat-empty-state"]')
    end
  end

  context 'when New Chat button is clicked from existing chat' do
    it 'creates a new chat' do
      # First open chat history
      find_by_testid('chat-back-button').click
      wait_for_requests

      find_by_testid('chat-threads-thread-box').click
      wait_for_requests

      # Click on the new chat button in the list
      find_by_testid('chat-new-button').click
      wait_for_requests

      # Verify a new chat is opened
      expect(page).to have_css('[data-testid="gl-duo-chat-empty-state"]')
    end
  end
end
