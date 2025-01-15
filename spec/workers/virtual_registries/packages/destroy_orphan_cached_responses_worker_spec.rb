# frozen_string_literal: true

require 'spec_helper'

RSpec.describe VirtualRegistries::Packages::DestroyOrphanCachedResponsesWorker, type: :worker, feature_category: :virtual_registry do
  let(:worker) { described_class.new }
  let(:model) { ::VirtualRegistries::Packages::Maven::Cache::Entry }

  describe '#perform_work' do
    subject(:perform_work) { worker.perform_work(model.name) }

    it { is_expected.to be_nil }
  end
end
