# frozen_string_literal: true

require 'spec_helper'

RSpec.describe MergeRequest::Reminder, feature_category: :code_review_workflow do
  let_it_be(:user)    { create(:user) }
  let_it_be(:project) { create(:project, :public, :repository) }
  let_it_be(:merge_request) { create(:merge_request, source_project: project, target_project: project, author: user) }

  let(:reminder) do
    create(
      :merge_request_reminder,
      project: project,
      user: user,
      merge_request: merge_request
    )
  end

  it { expect(reminder).to be_valid }
end
