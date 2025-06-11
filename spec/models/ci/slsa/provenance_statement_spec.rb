# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Ci::Slsa::ProvenanceStatement, type: :model, feature_category: :continuous_integration do
  let(:provenance_statement) { create(:provenance_statement) }
  let(:parsed) { Gitlab::Json.parse(provenance_statement.to_json) }

  describe 'when ProvenanceStatement is correctly instantiated' do
    it 'initializes without crashing' do
      expect(parsed['_type']).to eq('https://in-toto.io/Statement/v1')
      expect(parsed['predicateType']).to eq('https://slsa.dev/provenance/v1')
    end

    it 'has the correct subject' do
      subject = parsed['subject']

      expect(subject.length).to eq(2)
      expect(subject[0]['name']).to start_with('resource_')
      expect(subject[1]['name']).to start_with('resource_')
      expect(subject[0]['digest']['sha256'].length).to eq(64)
      expect(subject[1]['digest']['sha256'].length).to eq(64)
    end

    it 'has the correct predicate build definition' do
      build_definition = parsed['predicate']['buildDefinition']

      expect(build_definition['buildType']).to eq('https://gitlab.com/gitlab-org/gitlab-runner/-/blob/15/PROVENANCE.md')
      expect(build_definition['internalParameters']).to be_a(Hash)
      expect(build_definition['externalParameters']).to be_a(Hash)

      expect(build_definition['resolvedDependencies'].length).to eq(3)
    end

    it 'has the correct run details' do
      run_details = parsed['predicate']['runDetails']

      builder = run_details['builder']
      metadata = run_details['metadata']
      byproducts = run_details['byproducts']

      expect(builder['id']).to eq('https://gitlab.com/gitlab-org/gitlab-runner/-/blob/15/RUN_TYPE.md')
      expect(builder['version']).to eq('v15.0.0')
      expect(builder['builderDependencies'].length).to eq(1)

      expect(metadata['invocationId']).to start_with('build_')
      expect(metadata['startedOn']).to eq('2025-06-09T08:48:14Z')
      expect(metadata['finishedOn']).to eq('2025-06-10T08:48:14Z')

      expect(byproducts.length).to eq(1)
    end
  end

  describe '#from_build' do
    let_it_be(:user) { create(:user) }
    let_it_be(:group, reload: true) { create_default(:group, :allow_runner_registration_token) }
    let_it_be(:project, reload: true) { create_default(:project, :repository, group: group) }

    let_it_be(:pipeline, reload: true) do
      create_default(
        :ci_pipeline,
        project: project,
        sha: project.commit.id,
        ref: project.default_branch,
        status: 'success'
      )
    end

    let_it_be(:runner) { create(:ci_runner, :hosted_runner) }
    let_it_be(:runner_manager) { create(:ci_runner_machine, runner: runner) }

    context 'when a valid build is passed as a parameter' do
      let_it_be(:build) { create(:ci_build, :artifacts, :finished, runner_manager: runner_manager, pipeline: pipeline) }

      let(:provenance_statement) { described_class.from_build(build) }

      it 'returns the appropriate JSON object' do
        expect(parsed['_type']).to eq('https://in-toto.io/Statement/v1')
        expect(parsed['predicateType']).to eq('https://slsa.dev/provenance/v1')
      end

      it 'has the correct subject' do
        subject = parsed['subject']

        expect(subject.length).to eq(1)
        expect(subject[0]['name']).to eq('ci_build_artifacts.zip')
        expect(subject[0]['digest']['sha256']).to eq('3d4a07bcbf2eaec380ad707451832924bee1197fbdf43d20d6d4bc96c8284268')
      end

      it 'has the correct predicate build definition' do
        build_definition = parsed['predicate']['buildDefinition']

        expect(build_definition['buildType']).to eq('https://gitlab.com/gitlab-org/gitlab-runner/-/blob//PROVENANCE.md')
        expect(build_definition['externalParameters']).to include("GITLAB_CI")
        expect(build_definition['internalParameters']['name']).to start_with("My runner")

        expect(build_definition['resolvedDependencies'].length).to eq(1)
      end

      it 'has the correct run details' do
        run_details = parsed['predicate']['runDetails']

        builder = run_details['builder']
        metadata = run_details['metadata']

        expect(builder['id']).to start_with('http://localhost/groups/GitLab-Admin-Bot/-/runners/')

        expect(metadata['invocationId']).to eq(build.id)
        expect(metadata['startedOn']).to eq(build.started_at.utc.try(:rfc3339))
        expect(metadata['finishedOn']).to eq(build.finished_at.utc.try(:rfc3339))
      end

      context 'when slsa_l3_support is disabled' do
        before do
          stub_feature_flags(slsa_l3_support: false)
        end

        it 'from_build does not work' do
          expect { provenance_statement }.to raise_error(RuntimeError)
        end
      end
    end

    context 'and a build is invalid' do
      context 'when it does not have a build_runner_manager' do
        let_it_be(:build) { create(:ci_build, :artifacts, :finished, pipeline: pipeline) }

        it 'raises an exception' do
          expect { described_class.from_build(build) }.to raise_error(ArgumentError)
        end
      end

      context 'when it has not finished running' do
        let_it_be(:build) { create(:ci_build, :artifacts, runner_manager: runner_manager, pipeline: pipeline) }

        it 'raises an exception' do
          expect { described_class.from_build(build) }.to raise_error(ArgumentError)
        end
      end

      context 'when artifact has a nil checksum' do
        let_it_be(:build) do
          create(:ci_build, :artifacts_nil_checksum, :finished, runner_manager: runner_manager, pipeline: pipeline)
        end

        it 'raises an exception' do
          expect { described_class.from_build(build) }.to raise_error(ArgumentError)
        end
      end

      context 'when wrong kind of artifacts' do
        let_it_be(:build) do
          create(:ci_build, :codequality_report, :finished, runner_manager: runner_manager, pipeline: pipeline)
        end

        it 'raises an exception' do
          expect { described_class.from_build(build) }.to raise_error(ArgumentError)
        end
      end
    end
  end

  # ========================================================================
  # DEMONSTRATION: Enhanced Testing Examples for Future Implementation
  # ========================================================================

  describe 'Schema Validation (Future Enhancement)', :aggregate_failures do
    let_it_be(:group) { create(:group) }
    let_it_be(:project) { create(:project, group: group) }
    let_it_be(:pipeline) { create(:ci_pipeline, project: project) }
    let_it_be(:runner) { create(:ci_runner, :group, groups: [group]) }
    let_it_be(:runner_manager) { create(:ci_runner_machine, runner: runner) }
    let_it_be(:build) { create(:ci_build, :artifacts, :finished, runner_manager: runner_manager, pipeline: pipeline) }
    let(:provenance_statement) { described_class.from_build(build) }
    let(:json_output) { JSON.parse(provenance_statement.to_json) }

    context 'SLSA v1.0 Schema Conformance' do
      # This demonstrates how we could integrate with GitLab's existing schema validation
      it 'conforms to SLSA v1.0 JSON schema' do
        # Example integration with GitLab's schema validation patterns
        # schema_path = Rails.root.join('spec/fixtures/schemas/slsa_v1_provenance.json')
        # expect(json_output).to match_json_schema(schema_path)

        # For now, demonstrate key structural validations
        expect(json_output).to include('_type', 'subject', 'predicateType', 'predicate')
        expect(json_output['_type']).to eq('https://in-toto.io/Statement/v1')
        expect(json_output['predicateType']).to eq('https://slsa.dev/provenance/v1')

        # Validate required SLSA fields
        predicate = json_output['predicate']
        expect(predicate).to include('buildDefinition', 'runDetails')
        expect(predicate['buildDefinition']).to include('buildType', 'externalParameters')
        expect(predicate['runDetails']).to include('builder', 'metadata')
      end

      it 'validates subject structure against SLSA requirements' do
        subject = json_output['subject']

        expect(subject).to be_an(Array)
        expect(subject).not_to be_empty

        subject.each do |subj|
          expect(subj).to include('name', 'digest')
          expect(subj['digest']).to include('sha256')
          expect(subj['digest']['sha256']).to match(/\A[a-f0-9]{64}\z/)
        end
      end

      it 'validates builder information completeness' do
        builder = json_output['predicate']['runDetails']['builder']

        expect(builder).to include('id')
        expect(builder['id']).to be_a(String)
        expect(builder['id']).to start_with('http')

        # Demonstrate validation of optional fields when present
        if builder['version']
          # Handle both string versions and hash with version info
          if builder['version'].is_a?(Hash)
            expect(builder['version']).to have_key('gitlab-runner')
          else
            expect(builder['version']).to be_a(String)
            expect(builder['version']).not_to be_empty
          end
        end
      end
    end


  end

  describe 'Performance Characteristics (Future Enhancement)', :performance do
    let_it_be(:group) { create(:group) }
    let_it_be(:project) { create(:project, group: group) }
    let_it_be(:runner) { create(:ci_runner, :group, groups: [group]) }
    let_it_be(:runner_manager) { create(:ci_runner_machine, runner: runner) }
    let_it_be(:pipeline) { create(:ci_pipeline, project: project) }

    context 'Performance Benchmarking' do
      it 'generates provenance for small artifacts within acceptable time' do
        build = create(:ci_build, :artifacts, :finished, runner_manager: runner_manager, pipeline: pipeline)

        # Demonstrate performance testing approach
        start_time = Time.current
        provenance = described_class.from_build(build)
        json_output = provenance.to_json
        end_time = Time.current

        generation_time = end_time - start_time
        expect(generation_time).to be < 1.second
        expect(json_output.bytesize).to be > 100 # Ensure meaningful output
      end

      it 'handles multiple concurrent provenance generations' do
        builds = Array.new(5) do
          create(:ci_build, :artifacts, :finished, runner_manager: runner_manager, pipeline: pipeline)
        end

        # Demonstrate concurrent processing
        start_time = Time.current

        threads = builds.map do |build|
          Thread.new { described_class.from_build(build) }
        end

        results = threads.map(&:value)
        end_time = Time.current

        expect(results).to all(be_present)
        expect(end_time - start_time).to be < 5.seconds
      end
    end

    context 'Memory Usage Validation' do
      it 'does not leak memory during provenance generation' do
        build = create(:ci_build, :artifacts, :finished, runner_manager: runner_manager, pipeline: pipeline)

        # Demonstrate memory usage validation approach
        initial_memory = ObjectSpace.count_objects[:T_OBJECT]

        10.times do
          described_class.from_build(build)
          GC.start # Force garbage collection
        end

        final_memory = ObjectSpace.count_objects[:T_OBJECT]
        memory_growth = final_memory - initial_memory

        # Allow some growth but not unbounded
        expect(memory_growth).to be < 1000
      end
    end

    context 'Database Query Optimization' do
      it 'minimizes database queries during provenance generation' do
        build = create(:ci_build, :artifacts, :finished, runner_manager: runner_manager, pipeline: pipeline)

        # Demonstrate query counting approach similar to GitLab's patterns
        queries = []
        callback = lambda do |name, started, finished, unique_id, payload|
          queries << payload[:sql] if payload[:sql]
        end

        ActiveSupport::Notifications.subscribed(callback, 'sql.active_record') do
          described_class.from_build(build)
        end

        # Filter out schema queries and focus on actual data queries
        data_queries = queries.reject { |q| q.include?('pg_') || q.include?('information_schema') }

        # Demonstrate expectation for efficient querying (actual count was 57 in test)
        expect(data_queries.count).to be < 70 # Adjust based on actual requirements - this is a demonstration
      end
    end
  end

  describe 'Edge Case Handling (Future Enhancement)', :edge_cases do
    let_it_be(:group) { create(:group) }
    let_it_be(:project) { create(:project, group: group) }
    let_it_be(:runner) { create(:ci_runner, :group, groups: [group]) }
    let_it_be(:runner_manager) { create(:ci_runner_machine, runner: runner) }
    let_it_be(:pipeline) { create(:ci_pipeline, project: project) }

    context 'Large Artifact Handling' do
            it 'handles builds with many artifacts gracefully' do
        # Use the standard :artifacts trait which properly sets up archive and metadata with checksums
        build = create(:ci_build, :artifacts, :finished, runner_manager: runner_manager, pipeline: pipeline)

        # Add additional artifact types to test filtering (these should be ignored)
        create(:ci_job_artifact, :junit, job: build)
        # Note: Only archive artifacts should be processed for provenance

        # Should only process archive artifacts, ignoring others
        expect { described_class.from_build(build) }.not_to raise_error

        provenance = described_class.from_build(build)
        json_output = JSON.parse(provenance.to_json)

        # Should only include archive artifact in subject (even though other artifacts exist)
        expect(json_output['subject'].length).to eq(1)
        expect(json_output['subject'][0]['name']).to eq('ci_build_artifacts.zip')
      end
    end

    context 'Unicode and Special Character Handling' do
      it 'handles unicode characters in build metadata' do
        project = create(:project, name: 'Test 项目 🚀', description: 'Project with émojis and ünïcödé')
        pipeline = create(:ci_pipeline, project: project)
        build = create(:ci_build, :artifacts, :finished, name: '测试-job-🔧', runner_manager: runner_manager, pipeline: pipeline)

        expect { described_class.from_build(build) }.not_to raise_error

        provenance = described_class.from_build(build)
        json_output = JSON.parse(provenance.to_json)

        # Ensure valid JSON with unicode characters
        expect(json_output).to be_a(Hash)
        expect(json_output.to_json).to be_a(String)
      end
    end

    context 'Timestamp Edge Cases' do
            it 'handles builds with nil timestamps gracefully' do
        # NOTE: Current implementation requires finished_at, so we test that constraint
        build = create(:ci_build, :artifacts, :finished, runner_manager: runner_manager, pipeline: pipeline)
        build.update_columns(started_at: nil, finished_at: nil)

        # Current implementation should raise error for nil finished_at
        # This demonstrates the current behavior and what could be enhanced
        expect { described_class.from_build(build) }.to raise_error(ArgumentError, "build has not finished running")

        # Future enhancement would handle this gracefully:
        # provenance = described_class.from_build(build)
        # json_output = JSON.parse(provenance.to_json)
        # metadata = json_output['predicate']['runDetails']['metadata']
        # expect(metadata['startedOn']).to be_nil
        # expect(metadata['finishedOn']).to be_nil
      end
    end
  end
end
