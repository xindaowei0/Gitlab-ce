# frozen_string_literal: true

require 'spec_helper'

RSpec.describe ::Ml::DestroyExperimentService, feature_category: :mlops do
  let_it_be(:project) { create(:project) }
  let_it_be(:user) { project.first_owner }
  let_it_be(:experiment) { create(:ml_experiments, project: project) }
  let_it_be(:model) { create(:ml_models, project: project) }
  let_it_be(:experiment_with_model) { create(:ml_experiments, project: project, model_id: model.id) }

  let(:service) { described_class.new(experiment.project, experiment, user) }

  describe '#execute' do
    subject(:destroy_result) { service.execute }

    context 'when experiment is successfully destroyed' do
      it 'returns a success response' do
        expect(destroy_result).to be_success
      end

      it 'destroys the experiment' do
        expect(destroy_result).to be_success
        expect(destroy_result.payload[:experiment]).to eq(experiment)
        expect(Ml::Experiment.find_by(id: experiment.id)).to be_nil
      end

      # it 'creates an audit event' do
      #   expect(Gitlab::Audit::Auditor).to receive(:audit).with(
      #     name: 'ml_experiment_destroyed',
      #     author: user,
      #     scope: experiment.project,
      #     target: experiment,
      #     message: "Experiment #{experiment.name} destroyed"
      #   )
      #
      #   destroy_result
      # end
    end

    context 'when experiment fails to destroy' do
      before do
        allow(experiment).to receive(:destroy).and_return(false)
      end

      it 'returns an error response' do
        expect(destroy_result).to be_error
      end

      it 'does not create an audit event' do
        expect(Gitlab::Audit::Auditor).not_to receive(:audit)

        destroy_result
      end
    end

    context 'when experiment is associated with a model' do
      let(:experiment) { experiment_with_model }

      it 'returns an error response' do
        expect(destroy_result).to be_error
        expect(destroy_result.message[0]).to eq('Cannot delete an experiment associated to a model')
      end

      it 'does not destroy the experiment' do
        expect { destroy_result }.not_to change { Ml::Experiment.count }
      end
    end
  end
end
