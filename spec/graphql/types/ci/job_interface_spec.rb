# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Types::Ci::JobInterface, feature_category: :continuous_integration do
  it 'has the correct name' do
    expect(described_class.graphql_name).to eq('CiJobInterface')
  end

  it 'has the expected fields' do
    expected_fields = %w[
      active
      allow_failure
      artifacts
      cancelable
      commit_path
      coverage
      created_by_tag
      detailed_status
      duration
      finished_at
      id
      manual_job
      name
      pipeline
      playable
      ref_name
      ref_path
      retryable
      runner
      scheduled_at
      short_sha
      stage
      status
      stuck
      tags
      triggered
      user_permissions
    ]

    expect(described_class.own_fields.size).to eq(expected_fields.size)
    expect(described_class).to include_graphql_fields(*expected_fields)
  end

  describe ".resolve_type" do
    let_it_be(:user) { create(:user) }
    let_it_be(:job) { create(:ci_build) }

    subject { described_class.resolve_type(job, { current_user: user }) }

    it { is_expected.to eq Types::Ci::JobType }
  end
end
