# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Projects::MarkForDeletionService, feature_category: :groups_and_projects do
  let_it_be(:user) { create(:user) }
  let_it_be(:project) { create(:project) }
  let(:params) { { param: true } }
  let(:service) { described_class.new(project, user, params) }

  context 'when in FOSS', unless: Gitlab.ee? do
    describe '#execute' do
      it 'delegates to Projects::DestroyService with the same parameters' do
        expect_next_instance_of(Projects::DestroyService, project, user, params) do |destroy_service|
          expect(destroy_service).to receive(:execute)
        end

        service.execute
      end
    end

    describe '#async_execute' do
      it 'delegates to Projects::DestroyService#async_execute with the same parameters' do
        expect_next_instance_of(Projects::DestroyService, project, user, params) do |destroy_service|
          expect(destroy_service).to receive(:async_execute)
        end

        service.async_execute
      end
    end
  end
end
