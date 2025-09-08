# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'Job confirmation integration', :clean_gitlab_redis_cache, feature_category: :continuous_integration do
  let_it_be(:project) { create(:project) }
  let_it_be(:pipeline) { create(:ci_pipeline, project: project) }
  let_it_be(:runner) { create(:ci_runner, :project, projects: [project]) }
  let_it_be(:runner_manager) { create(:ci_runner_machine, runner: runner, system_xid: 'abc') }

  let!(:build) { create(:ci_build, :pending, :queued, pipeline: pipeline) }

  describe 'Full job confirmation workflow' do
    context 'with runner supporting two_phase_commit' do
      let(:runner_params) do
        {
          token: runner.token,
          system_id: runner_manager.system_xid,
          info: {
            features: {
              two_phase_commit: true
            }
          }
        }
      end

      it 'follows the complete job confirmation workflow' do
        # Step 1: Runner requests a job
        post '/api/v4/jobs/request', params: runner_params

        expect(response).to have_gitlab_http_status(:created)
        job_response = Gitlab::Json.parse(response.body)
        job_id = job_response['id']
        job_token = job_response['token']

        # Verify job is assigned to runner but still pending
        job = Ci::Build.find(job_id)
        expect(job).to be_pending
        expect(job.runner_id).to eq(runner.id)
        expect(job.runner_manager).to be_nil
        expect(job.waiting_for_runner_ack?).to be_truthy
        expect(job.runner_manager_id_waiting_for_ack).to eq(runner_manager.id)

        # Verify job is removed from pending builds queue
        expect(Ci::PendingBuild.where(build: job)).to be_empty

        # Step 2: Runner sends keep-alive signals using PUT /jobs/:id with state=pending
        3.times do
          put "/api/v4/jobs/#{job_id}", params: {
            token: job_token,
            state: 'pending'
          }

          expect(response).to have_gitlab_http_status(:ok)
          expect(response.body).to eq('200')

          # Job should still be pending
          job.reload
          expect(job).to be_pending
          expect(job.runner_manager_id_waiting_for_ack).to eq(runner_manager.id)
        end

        # Step 3: Runner accepts the job using PUT /jobs/:id with state=running
        put "/api/v4/jobs/#{job_id}", params: {
          token: job_token,
          state: 'running'
        }

        expect(response).to have_gitlab_http_status(:ok)
        expect(response.body).to eq('200')

        # Verify job transitioned to running
        job.reload
        expect(job).to be_running
        expect(job.started_at).to be_present
        expect(job.runner_manager_id_waiting_for_ack).to be_nil
        expect(job.waiting_for_runner_ack?).to be_falsey

        # Verify running build tracking entry was created
        running_build = Ci::RunningBuild.find_by(build: job)
        expect(running_build).to be_present
        expect(running_build.runner_id).to eq(runner.id)

        # Step 4: Runner can now update job status normally using PUT /jobs/:id
        put "/api/v4/jobs/#{job_id}", params: {
          token: job_token,
          state: 'success'
        }

        expect(response).to have_gitlab_http_status(:ok)

        job.reload
        expect(job).to be_success
        expect(job.finished_at).to be_present
      end
    end

    context 'with legacy runner (no two_phase_commit support)' do
      let(:runner_params) do
        {
          token: runner.token,
          system_id: runner_manager.system_xid,
          info: {
            features: {
              other_feature: true
            }
          }
        }
      end

      it 'follows the legacy workflow (direct transition to running)' do
        # Step 1: Runner requests a job
        post '/api/v4/jobs/request', params: runner_params

        expect(response).to have_gitlab_http_status(:created)
        job_response = Gitlab::Json.parse(response.body)
        job_id = job_response['id']
        job_token = job_response['token']

        # Verify job transitioned directly to running
        job = Ci::Build.find(job_id)
        expect(job).to be_running
        expect(job.runner_id).to eq(runner.id)
        expect(job.runner_manager).to eq(runner_manager)
        expect(job.started_at).to be_present

        # Verify job is removed from pending builds queue
        expect(Ci::PendingBuild.where(build: job)).to be_empty

        # Verify running build tracking entry was created
        running_build = Ci::RunningBuild.find_by(build: job)
        expect(running_build).to be_present

        # Step 2: Runner can update job status normally
        put "/api/v4/jobs/#{job_id}", params: {
          token: job_token,
          state: 'success'
        }

        expect(response).to have_gitlab_http_status(:ok)

        job.reload
        expect(job).to be_success
        expect(job.finished_at).to be_present
      end

      context 'when allow_runner_job_acknowledgement feature flag is disabled' do
        before do
          stub_feature_flags(allow_runner_job_acknowledgement: false)
        end

        context 'with runner supporting two_phase_commit' do
          let(:runner_params) do
            {
              token: runner.token,
              system_id: runner_manager.system_xid,
              info: {
                features: {
                  two_phase_commit: true
                }
              }
            }
          end

          it 'follows the legacy workflow (direct transition to running)' do
            # Step 1: Runner requests a job
            post '/api/v4/jobs/request', params: runner_params

            expect(response).to have_gitlab_http_status(:created)
            job_response = Gitlab::Json.parse(response.body)
            job_id = job_response['id']
            job_token = job_response['token']

            # Verify job transitioned directly to running (feature flag disabled)
            job = Ci::Build.find(job_id)
            expect(job).to be_running
            expect(job.runner_id).to eq(runner.id)
            expect(job.runner_manager).to eq(runner_manager)
            expect(job.started_at).to be_present
            expect(job.waiting_for_runner_ack?).to be_falsey

            # Verify job is removed from pending builds queue
            expect(Ci::PendingBuild.where(build: job)).to be_empty

            # Verify running build tracking entry was created
            running_build = Ci::RunningBuild.find_by(build: job)
            expect(running_build).to be_present

            # Step 2: Runner can update job status normally
            put "/api/v4/jobs/#{job_id}", params: {
              token: job_token,
              state: 'success'
            }

            expect(response).to have_gitlab_http_status(:ok)

            job.reload
            expect(job).to be_success
            expect(job.finished_at).to be_present
          end

          it 'rejects two-phase commit workflow attempts' do
            # Step 1: Runner requests a job
            post '/api/v4/jobs/request', params: runner_params

            expect(response).to have_gitlab_http_status(:created)
            job_response = Gitlab::Json.parse(response.body)
            job_id = job_response['id']
            job_token = job_response['token']

            # Job should be running already (feature flag disabled)
            job = Ci::Build.find(job_id)
            expect(job).to be_running

            # Step 2: Attempt to send keep-alive signals (should be rejected)
            put "/api/v4/jobs/#{job_id}", params: {
              token: job_token,
              state: 'pending'
            }

            # Should return 400 because job is already running
            expect(response).to have_gitlab_http_status(:bad_request)
          end
        end

        context 'with legacy runner (no two_phase_commit support)' do
          let(:runner_params) do
            {
              token: runner.token,
              system_id: runner_manager.system_xid,
              info: {
                features: {
                  other_feature: true
                }
              }
            }
          end

          it 'follows the legacy workflow normally' do
            # Step 1: Runner requests a job
            post '/api/v4/jobs/request', params: runner_params

            expect(response).to have_gitlab_http_status(:created)
            job_response = Gitlab::Json.parse(response.body)
            job_id = job_response['id']
            job_token = job_response['token']

            # Verify job transitioned directly to running
            job = Ci::Build.find(job_id)
            expect(job).to be_running
            expect(job.runner_id).to eq(runner.id)
            expect(job.runner_manager).to eq(runner_manager)
            expect(job.started_at).to be_present

            # Step 2: Runner can update job status normally
            put "/api/v4/jobs/#{job_id}", params: {
              token: job_token,
              state: 'success'
            }

            expect(response).to have_gitlab_http_status(:ok)

            job.reload
            expect(job).to be_success
            expect(job.finished_at).to be_present
          end
        end
      end
    end
  end

  describe 'Error scenarios in job confirmation workflow' do
    let(:runner_params) do
      {
        token: runner.token,
        system_id: runner_manager.system_xid,
        info: {
          features: {
            two_phase_commit: true
          }
        }
      }
    end

    it 'handles runner going offline before accepting job' do
      # Step 1: Runner requests a job
      post '/api/v4/jobs/request', params: runner_params

      expect(response).to have_gitlab_http_status(:created)
      job_response = Gitlab::Json.parse(response.body)
      job_id = job_response['id']

      # Verify job is assigned but pending
      job = Ci::Build.find(job_id)
      expect(job).to be_pending
      expect(job.runner_id).to eq(runner.id)

      # Simulate runner going offline - no more keep-alive signals
      # In a real scenario, a background job would eventually timeout
      # and return the job to the queue, but that's not implemented yet
      # as per the issue requirements
    end

    it 'prevents other runners from picking up assigned job' do
      # Step 1: First runner requests a job
      post '/api/v4/jobs/request', params: runner_params

      expect(response).to have_gitlab_http_status(:created)
      job_response = Gitlab::Json.parse(response.body)
      job_id = job_response['id']

      # Verify job is assigned and removed from queue
      job = Ci::Build.find(job_id)
      expect(job).to be_pending
      expect(job.runner_id).to eq(runner.id)
      expect(Ci::PendingBuild.where(build: job)).to be_empty

      # Step 2: Second runner tries to request a job
      other_runner = create(:ci_runner, :project, projects: [project])
      post '/api/v4/jobs/request', params: {
        token: other_runner.token,
        info: { features: { two_phase_commit: true } }
      }

      # Should not get the already assigned job
      expect(response).to have_gitlab_http_status(:no_content)
    end
  end
end
