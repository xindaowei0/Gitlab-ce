# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Namespaces::CascadeWebBasedCommitSigningEnabledWorker, type: :worker, feature_category: :ai_abstraction_layer do
  let(:group) { create(:group) }
  let(:web_based_commit_signing_enabled) { false }

  subject(:worker) { described_class.new }

  describe '#perform' do
    it 'calls cascade_for_group on service with the correct argument' do
      expect_next_instance_of(Namespaces::CascadeWebBasedCommitSigningEnabledService,
        web_based_commit_signing_enabled) do |service|
        expect(service).to receive(:cascade_for_group).with(group)
      end

      worker.perform(group.id)
    end
  end
end
