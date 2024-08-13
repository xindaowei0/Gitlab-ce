# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Ci::JobToken::Authorization, feature_category: :secrets_management do
  let_it_be(:source_project) { create(:project) }
  let_it_be(:target_project) { create(:project) }
  let_it_be(:another_project) { create(:project) }

  describe 'associations' do
    it { is_expected.to belong_to(:source_project).class_name('Project') }
    it { is_expected.to belong_to(:target_project).class_name('Project') }
  end

  describe '.log' do
    subject(:log_authorization) do
      described_class.log(source_project: source_project, target_project: target_project)
    end

    context 'when authorization does not exist' do
      it 'creates a new authorization' do
        expect { log_authorization }.to change { described_class.count }.by(1)
        expect(described_class.last).to have_attributes(
          source_project: source_project,
          target_project: target_project)
      end
    end

    context 'when authorization for another project exists' do
      let!(:existing_authorization) do
        create(:ci_job_token_authorization,
          source_project: source_project,
          target_project: another_project)
      end

      it 'creates a new authorization' do
        expect { log_authorization }.to change { described_class.count }.by(1)

        expect(described_class.last).to have_attributes(
          source_project: source_project,
          target_project: target_project)
      end
    end

    context 'when authorization for the same projects already exists' do
      let!(:existing_authorization) do
        create(:ci_job_token_authorization,
          source_project: source_project,
          target_project: target_project,
          last_authorized_at: 1.day.ago)
      end

      it 'updates the timestamp instead of creating a new record' do
        expect { log_authorization }
          .to change { existing_authorization.last_authorized_at }
          .and_not change { described_class.count }
      end
    end
  end
end
