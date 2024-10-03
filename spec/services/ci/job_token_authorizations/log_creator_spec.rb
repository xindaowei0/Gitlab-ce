# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Ci::JobTokenAuthorizations::LogCreator, feature_category: :continuous_integration do
  let_it_be(:project) { create(:project) }
  let_it_be(:build) { create(:ci_build, project: project) }
  let_it_be(:user) { create(:user) }
  let(:params) { { ability: 'some_ability', subject: 'some_subject' } }

  subject(:log_creator) { described_class.new(user, params) }

  describe '#execute' do
    context 'for user with ci_job_token_scope' do
      before do
        allow(user).to receive(:ci_job_token_scope).and_return(
          instance_double(Ci::JobTokenScope, current_project: project, job: build)
        )
      end

      it 'creates a new authorization log' do
        expect { log_creator.execute }.to change { Ci::JobToken::AuthorizationLog.count }.by(1)

        log = Ci::JobToken::AuthorizationLog.last
        expect(log.project).to eq(project)
        expect(log.build).to eq(build)
        expect(log.user).to eq(user)
        expect(log.ability).to eq(params[:ability])
        expect(log.subject).to eq(params[:subject])
      end
    end

    context 'for user without ci_job_token_scope' do
      before do
        allow(user).to receive(:ci_job_token_scope).and_return(nil)
      end

      it 'does not create a new authorization log' do
        expect { log_creator.execute }.not_to change { Ci::JobToken::AuthorizationLog.count }
      end
    end
  end
end
