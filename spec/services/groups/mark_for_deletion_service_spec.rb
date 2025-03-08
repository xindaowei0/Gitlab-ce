# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Groups::MarkForDeletionService, feature_category: :groups_and_projects do
  let_it_be(:user) { create(:user) }
  let_it_be(:group) { create(:group) }
  let(:params) { { param: true } }
  let(:service) { described_class.new(group, user, params) }

  context 'when in FOSS', unless: Gitlab.ee? do
    describe '#execute' do
      it 'delegates to Groups::DestroyService with the same parameters' do
        expect_next_instance_of(Groups::DestroyService, group, user, params) do |destroy_service|
          expect(destroy_service).to receive(:execute)
        end

        service.execute
      end
    end

    describe '#async_execute' do
      it 'delegates to Groups::DestroyService#async_execute with the same parameters' do
        expect_next_instance_of(Groups::DestroyService, group, user, params) do |destroy_service|
          expect(destroy_service).to receive(:async_execute)
        end

        service.async_execute
      end
    end
  end
end
