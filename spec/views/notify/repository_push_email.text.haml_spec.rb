# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'notify/repository_push_email.text.haml', feature_category: :source_code_management do
  let(:commit) { instance_double(Gitlab::Git::Commit, safe_message: commit_message).as_null_object }
  let(:commit_message) { "special char'acters" }

  let(:message) do
    instance_double(Gitlab::Email::Message::RepositoryPush, compare: double, commits: [commit]).as_null_object
  end

  before do
    assign(:message, message)
  end

  it 'does not escape special characters for plain text emails' do
    render

    expect(rendered).to have_content(commit_message)
  end
end
