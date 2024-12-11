# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Ci::RunScheduledBuildService, feature_category: :continuous_integration do
  let(:user) { create(:user) }
  let(:project) { create(:project) }
  let(:pipeline) { create(:ci_pipeline, project: project) }

  subject(:execute_service) { described_class.new(build).execute }

  context 'when user can update build' do
    before do
      project.add_developer(user)

      create(:protected_branch, :developers_can_merge, name: pipeline.ref, project: project)
    end

    context 'when build is scheduled' do
      context 'when scheduled_at is expired' do
        let(:build) { create(:ci_build, :expired_scheduled, user: user, project: project, pipeline: pipeline) }

        it 'can run the build' do
          expect { execute_service }.not_to raise_error

          expect(build).to be_pending
        end

        context 'when build has scoped user', :request_store do
          let(:scoped_user) { create(:user) }

          before do
            allow(user).to receive(:has_composite_identity?).and_return(true)
            build.update!(options: build.options.merge({ scoped_user_id: scoped_user.id }))
          end

          context 'when scoped user has permissions to run the build' do
            before do
              project.add_developer(scoped_user)
            end

            it 'can run the build' do
              expect { execute_service }.not_to raise_error

              expect(build).to be_pending
            end
          end

          context 'when scoped user does not have permissions to run the build' do
            it 'does not run the build' do
              expect { execute_service }.to raise_error(Gitlab::Access::AccessDeniedError)
            end
          end
        end

        context 'when build requires resource' do
          let(:resource_group) { create(:ci_resource_group, project: project) }

          before do
            build.update!(resource_group: resource_group)
          end

          it 'transits to waiting for resource status' do
            expect { execute_service }.to change { build.status }.from('scheduled').to('waiting_for_resource')
          end
        end
      end

      context 'when scheduled_at is not expired' do
        let(:build) { create(:ci_build, :scheduled, user: user, project: project, pipeline: pipeline) }

        it 'can not run the build' do
          expect { execute_service }.to raise_error(StateMachines::InvalidTransition)

          expect(build).to be_scheduled
        end
      end
    end

    context 'when build is not scheduled' do
      let(:build) { create(:ci_build, :created, user: user, project: project, pipeline: pipeline) }

      it 'can not run the build' do
        expect { execute_service }.to raise_error(StateMachines::InvalidTransition)

        expect(build).to be_created
      end
    end
  end

  context 'when user can not update build' do
    context 'when build is scheduled' do
      let(:build) { create(:ci_build, :scheduled, user: user, project: project, pipeline: pipeline) }

      it 'can not run the build' do
        expect { execute_service }.to raise_error(Gitlab::Access::AccessDeniedError)

        expect(build).to be_scheduled
      end
    end
  end
end
