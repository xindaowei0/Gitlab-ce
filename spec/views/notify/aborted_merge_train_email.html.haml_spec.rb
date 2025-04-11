# frozen_string_literal: true

require 'spec_helper'
require 'email_spec'

RSpec.describe 'notify/aborted_merge_train_email.html.haml', feature_category: :shared do
  let(:user) { build_stubbed(:user) }
  let(:merge_request) { build_stubbed(:merge_request) }
  let(:group) { build_stubbed(:group) }
  let(:project) { build_stubbed(:project, group: group) }

  before do
    allow(view).to receive(:message) { instance_double(Mail::Message, subject: 'Subject') }
    assign(:project, project)
    assign(:approved_by, user)
    assign(:merge_request, merge_request)
  end

  it 'contains information about aborted merge train' do
    render

    expect(rendered).to have_content(merge_request.to_reference.to_s)
    expect(rendered).to have_content("was removed from the merge train")
    expect(rendered).to have_content(user.name.to_s)
  end
end
