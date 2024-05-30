# frozen_string_literal: true

require 'spec_helper'

RSpec.describe MergeRequests::ProcessAutoMergeFromEventWorker, feature_category: :code_review_workflow do
  it_behaves_like 'process auto merge from event worker' do
    let(:event) { MergeRequests::TitleDescriptionUpdateEvent.new(data: data) }
  end
end
