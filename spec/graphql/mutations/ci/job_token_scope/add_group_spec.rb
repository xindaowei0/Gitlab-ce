# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Mutations::Ci::JobTokenScope::AddGroup, feature_category: :continuous_integration do
  let(:mutation) do
    described_class.new(object: nil, context: { current_user: current_user }, field: nil)
  end

  describe '#resolve' do # rubocop:disable RSpec/EmptyExampleGroup -- adding empty CE base test for EE audit log testing
    let_it_be(:project) do
      create(:project, ci_outbound_job_token_scope_enabled: true).tap(&:save!)
    end

    let_it_be(:target_project) { create(:project) }

    let(:target_project_path) { target_project.full_path }
    let(:mutation_args) { { project_path: project.full_path, target_project_path: target_project_path } }

    subject do
      mutation.resolve(**mutation_args)
    end
  end
end
