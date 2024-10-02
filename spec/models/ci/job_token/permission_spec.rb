# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Ci::JobToken::Permission, feature_category: :secrets_management do
  describe 'associations' do
    it { is_expected.to belong_to(:source_project).class_name('Project') }

    it { is_expected.to have_many(:project_scope_links).with_foreign_key(:job_token_permission_id) }
    it { is_expected.to have_many(:group_scope_links).with_foreign_key(:job_token_permission_id) }
  end

  describe 'validations' do
    describe 'policies' do
      using RSpec::Parameterized::TableSyntax

      where(:value, :valid) do
        nil                         | false
        []                          | false
        %w[read_build]              | true
        %w[read_build read_project] | true
        %w[read_issue]              | false
        { project: %w[read_build] } | false
      end

      with_them do
        let(:job_token_permission) { build(:ci_job_token_permission, policies: value) }

        it 'matches the json_schema for policies' do
          expect(job_token_permission.valid?).to eq(valid)
        end
      end
    end
  end
end
