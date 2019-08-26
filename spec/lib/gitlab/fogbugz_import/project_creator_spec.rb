# frozen_string_literal: true

require 'spec_helper'

describe Gitlab::FogbugzImport::ProjectCreator do
  let(:user) { create(:user) }

  let(:repo) do
    double(name: 'Vim',
           slug: 'vim',
           safe_name: 'vim',
           description: 'Test repo',
           path: 'vim',
           raw_data: '',
           owner: "owner",
           full_name: 'Vim repo',
           visibility_level: Gitlab::VisibilityLevel::INTERNAL)
  end

  let(:uri) { "https://testing.fogbugz.com" }
  let(:token) { "token" }
  let(:fb_session) { { uri: uri, token: token } }
  let(:project_creator) { described_class.new(repo, fb_session, user.namespace, user) }

  subject do
    project_creator.execute
  end

  it 'creates project with private visibility level' do
    expect(subject.persisted?).to eq(true)
    expect(subject.visibility_level).to eq(Gitlab::VisibilityLevel::PRIVATE)
  end
end
