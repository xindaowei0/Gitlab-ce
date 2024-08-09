# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Repositories::RemoveBlobsWorker, feature_category: :source_code_management do
  describe "#perform" do
    subject { described_class.perform(project.id, params) }

    let(:project) { create(:project, :public, :repository) }
    let(:params) { { blob_oids: [] } }

    let(:job_args) { [project.id, params] }

    it_behaves_like 'an idempotent worker' do
      it 'removes the blob' do
        perform_multiple(job_args)
      end
    end
  end
end
