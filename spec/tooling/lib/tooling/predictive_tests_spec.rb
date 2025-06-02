# frozen_string_literal: true

# rubocop:disable Gitlab/Json

require 'tempfile'
require 'fileutils'
require 'gitlab/rspec/all'
require_relative '../../../../tooling/lib/tooling/predictive_tests'

RSpec.describe Tooling::PredictiveTests, feature_category: :tooling do
  include StubENV

  let(:instance)                       { described_class.new }
  let(:matching_tests_initial_content) { 'initial_matching_spec' }
  let(:fixtures_mapping_content)       { '{}' }
  let(:event_tracker) { instance_double(Tooling::Events::TrackPipelineEvents, send_event: nil) }

  let(:test_strategy) { "described_class" }
  let(:todo_spec) { 'spec/models/todo_spec.rb' }
  let(:user_spec) { 'spec/models/user_spec.rb' }
  let(:integration_spec) { 'spec/integration/user_spec.rb' }
  let(:admin_controller_spec) { 'spec/controllers/admin_controller_spec.rb' }

  # Shared ENV variables
  let(:base_env_vars) do
    {
      'RSPEC_CHANGED_FILES_PATH' => changed_files_path,
      'RSPEC_MATCHING_TESTS_PATH' => matching_tests.path,
      'RSPEC_VIEWS_INCLUDING_PARTIALS_PATH' => views_with_partials.path,
      'FRONTEND_FIXTURES_MAPPING_PATH' => fixtures_mapping.path,
      'RSPEC_MATCHING_JS_FILES_PATH' => matching_js_files.path,
      'RSPEC_TESTS_MAPPING_ENABLED' => "false",
      'RSPEC_TESTS_MAPPING_PATH' => crystalball_mapping_file.path,
      'RSPEC_FAILED_TESTS_DIR' => File.dirname(rspec_failed_tests_file.path),
      'PREDICTIVE_TESTS_METRICS_PATH' => metrics_output_file.path,
      'PREDICTIVE_TESTS_TRACK_EVENTS' => 'true'
    }
  end

  attr_accessor :changed_files, :changed_files_path, :fixtures_mapping,
    :matching_js_files, :matching_tests, :views_with_partials,
    :rspec_failed_tests_file, :crystalball_mapping_file, :metrics_output_file

  around do |example|
    self.changed_files       = Tempfile.new('test-folder/changed_files.txt')
    self.changed_files_path  = changed_files.path
    self.fixtures_mapping    = Tempfile.new('test-folder/fixtures_mapping.txt')
    self.matching_js_files   = Tempfile.new('test-folder/matching_js_files.txt')
    self.matching_tests      = Tempfile.new('test-folder/matching_tests.txt')
    self.views_with_partials = Tempfile.new('test-folder/views_with_partials.txt')
    self.rspec_failed_tests_file = Tempfile.new('test-folder/rspec_all_failed_tests.txt')
    self.crystalball_mapping_file = Tempfile.new('test-folder/crystalball_mapping.json')
    self.metrics_output_file = Tempfile.new('test-folder/metrics_output.json')

    # See https://ruby-doc.org/stdlib-1.9.3/libdoc/tempfile/rdoc/
    #     Tempfile.html#class-Tempfile-label-Explicit+close
    begin
      # In practice, we let PredictiveTests create the file, and we just
      # use its file name.
      changed_files.close
      changed_files.unlink

      example.run
    ensure
      # Since example.run can create the file again, let's remove it again
      FileUtils.rm_f(changed_files_path)
      [fixtures_mapping, matching_js_files, matching_tests, views_with_partials,
        rspec_failed_tests_file, crystalball_mapping_file, metrics_output_file].each do |file|
        file.close
        file.unlink
      end
    end
  end

  before do
    stub_env(base_env_vars.merge('PREDICTIVE_TESTS_CALCULATE_METRICS' => 'false'))

    # We write some data to later on verify that we only append to this file.
    File.write(matching_tests.path, matching_tests_initial_content)
    File.write(fixtures_mapping.path, fixtures_mapping_content)

    allow(Gitlab).to receive(:configure)
    allow(Tooling::Events::TrackPipelineEvents).to receive(:new).and_return(event_tracker)
  end

  describe '#initialize' do
    context 'when metrics-related ENV variables are set' do
      before do
        stub_env(base_env_vars.merge(
          'PREDICTIVE_TESTS_CALCULATE_METRICS' => 'true',
          'RSPEC_FAILED_TESTS_DIR' => 'custom/failed/tests/dir',
          'PREDICTIVE_TESTS_STRATEGY' => 'coverage'
        ))
      end

      it 'sets metrics configuration correctly' do
        instance = described_class.new

        expect(instance.instance_variable_get(:@calculate_metrics)).to be true
        expect(
          instance.instance_variable_get(:@rspec_failed_tests_file)
        ).to eq('custom/failed/tests/dir/rspec_all_failed_tests.txt')
        expect(instance.instance_variable_get(:@predictive_tests_strategy)).to eq('coverage')
      end
    end

    context 'when metrics ENV variables use defaults' do
      before do
        stub_env(base_env_vars.merge(
          'PREDICTIVE_TESTS_CALCULATE_METRICS' => nil,
          'RSPEC_FAILED_TESTS_DIR' => nil,
          'PREDICTIVE_TESTS_STRATEGY' => nil,
          'PREDICTIVE_TESTS_METRICS_PATH' => nil
        ))
      end

      it 'uses default values' do
        instance = described_class.new

        expect(instance.instance_variable_get(:@calculate_metrics)).to be false
        expect(
          instance.instance_variable_get(:@rspec_failed_tests_file)
        ).to eq('tmp/latest_failed_tests/rspec_all_failed_tests.txt')
        expect(instance.instance_variable_get(:@predictive_tests_strategy)).to eq('described_class')
      end
    end
  end

  describe '#execute' do
    subject { instance.execute }

    context 'when ENV variables are missing' do
      before do
        stub_env(
          'RSPEC_CHANGED_FILES_PATH' => nil,
          'FRONTEND_FIXTURES_MAPPING_PATH' => ''
        )
      end

      it 'raises an error' do
        expect { subject }.to raise_error(
          '[predictive tests] Missing ENV variable(s): RSPEC_CHANGED_FILES_PATH,FRONTEND_FIXTURES_MAPPING_PATH.'
        )
      end
    end

    context 'when all ENV variables are provided' do
      before do
        change = double('GitLab::Change') # rubocop:disable RSpec/VerifiedDoubles
        allow(change).to receive_message_chain(:to_h, :values_at)
          .and_return([changed_files_content, changed_files_content])

        allow(Gitlab).to receive_message_chain(:merge_request_changes, :changes)
          .and_return([change])
      end

      context 'when no files were changed' do
        let(:changed_files_content) { '' }

        it 'does not change files other than RSPEC_CHANGED_FILES_PATH' do
          expect { subject }.not_to change { File.read(matching_tests.path) }
          expect { subject }.not_to change { File.read(views_with_partials.path) }
          expect { subject }.not_to change { File.read(fixtures_mapping.path) }
          expect { subject }.not_to change { File.read(matching_js_files.path) }
        end
      end

      context 'when some files used for frontend fixtures were changed' do
        let(:changed_files_content) { 'app/models/todo.rb' }
        let(:changed_files_matching_test) { 'spec/models/todo_spec.rb' }
        let(:matching_frontend_fixture) { 'tmp/tests/frontend/fixtures-ee/todos/todos.html' }

        let(:additional_matching_tests) do
          %w[
            spec/models/every_model_spec.rb
            spec/lib/gitlab/import_export/model_configuration_spec.rb
          ].sort.join(' ')
        end

        let(:fixtures_mapping_content) do
          JSON.dump(changed_files_matching_test => [matching_frontend_fixture]) # rubocop:disable Gitlab/Json
        end

        it 'writes to RSPEC_CHANGED_FILES_PATH with API contents and appends with matching fixtures' do
          subject

          expect(File.read(changed_files_path)).to eq("#{changed_files_content} #{matching_frontend_fixture}")
        end

        it 'appends the spec file to RSPEC_MATCHING_TESTS_PATH' do
          expect { subject }.to change { File.read(matching_tests.path) }
            .from(matching_tests_initial_content)
            .to("#{matching_tests_initial_content} #{additional_matching_tests} #{changed_files_matching_test}")
        end

        it 'does not change files other than RSPEC_CHANGED_FILES_PATH nor RSPEC_MATCHING_TESTS_PATH' do
          expect { subject }.not_to change { File.read(views_with_partials.path) }
          expect { subject }.not_to change { File.read(fixtures_mapping.path) }
          expect { subject }.not_to change { File.read(matching_js_files.path) }
        end
      end

      context 'when metrics calculation is enabled' do
        let(:changed_files_content) { 'app/models/todo.rb' }

        before do
          stub_env(base_env_vars.merge('PREDICTIVE_TESTS_CALCULATE_METRICS' => 'true'))
        end

        context 'with successful metrics calculation' do
          before do
            File.write(rspec_failed_tests_file, "#{todo_spec} #{user_spec}")
            File.write(crystalball_mapping_file.path, JSON.dump({
              'app/models/todo.rb' => [todo_spec],
              'app/models/user.rb' => [user_spec, integration_spec]
            }))
            allow(instance).to receive(:read_array_from_file).and_call_original
            allow(instance).to receive(:read_array_from_file).with(matching_tests.path)
              .and_return([todo_spec, user_spec])
          end

          it 'calculates and saves metrics' do
            subject

            expect(File.exist?(metrics_output_file.path)).to be true

            metrics_data = JSON.parse(File.read(metrics_output_file.path))
            expect(metrics_data).to include('timestamp', 'strategy', 'core_metrics', 'mapping_metrics')
          end

          it 'sends metrics using internal events' do
            subject

            expect(event_tracker).to have_received(:send_event).with(
              "glci_predictive_tests_metrics",
              label: "test-count",
              value: 2,
              property: test_strategy
            )

            expect(event_tracker).to have_received(:send_event).with(
              "glci_predictive_tests_metrics",
              label: "test-selection-accuracy",
              value: 100.0,
              property: test_strategy
            )

            expect(event_tracker).to have_received(:send_event).with(
              "glci_predictive_tests_metrics",
              label: "changed-files-mapped-ratio",
              # Both changed files have tests in mapping
              value: 100.0,
              property: test_strategy
            )
          end

          it 'does not send missed tests events when all failing tests are selected' do
            subject

            expect(event_tracker).not_to have_received(:send_event).with(
              "glci_predictive_tests_metrics",
              label: "missed-failing-tests",
              value: anything,
              property: anything
            )

            expect(event_tracker).not_to have_received(:send_event).with(
              "glci_predictive_tests_metrics",
              label: "failure-miss-rate",
              value: anything,
              property: anything
            )
          end
        end

        context 'when there are missed failing tests' do
          before do
            actual_failed_tests_path = File.join(File.dirname(rspec_failed_tests_file.path),
              'rspec_all_failed_tests.txt')
            File.write(actual_failed_tests_path, "#{admin_controller_spec} #{user_spec}")
            File.write(crystalball_mapping_file.path, JSON.dump({ 'app/models/todo.rb' => [todo_spec] }))
            allow(instance).to receive(:read_array_from_file).and_call_original
            allow(instance).to receive(:read_array_from_file).with(matching_tests.path)
              .and_return([todo_spec, user_spec])
          end

          it 'sends missed tests events when failed tests are not in selected tests' do
            subject

            expect(event_tracker).to have_received(:send_event).with(
              "glci_predictive_tests_metrics",
              label: "missed-failing-tests",
              value: 1, # admin_controller_spec is not in selected tests
              property: test_strategy
            )

            expect(event_tracker).to have_received(:send_event).with(
              "glci_predictive_tests_metrics",
              label: "failure-miss-rate",
              value: 50.0,
              property: test_strategy
            )
          end
        end

        context 'when metrics calculation fails' do
          before do
            actual_failed_tests_path = File.join(File.dirname(rspec_failed_tests_file.path),
              'rspec_all_failed_tests.txt')
            File.write(actual_failed_tests_path, todo_spec)
            File.write(crystalball_mapping_file.path, JSON.dump({ 'app/models/todo.rb' => [todo_spec] }))
            allow(instance).to receive(:calculate_metrics_data).and_raise(StandardError.new('Calculation failed'))
          end

          it 'handles errors gracefully and continues execution' do
            expect { subject }.not_to raise_error
          end

          it 'outputs warning message' do
            expect { subject }.to output(/Warning: Metrics calculation failed/).to_stdout
          end
        end
      end
    end
  end

  describe '#execute_test_selection' do
    subject { instance.send(:execute_test_selection) }

    before do
      allow(Tooling::FindChanges).to receive(:new).and_return(
        instance_double(Tooling::FindChanges, execute: nil)
      )
    end

    it 'executes the test selection process' do
      subject

      expect(Tooling::FindChanges).to have_received(:new).at_least(:once)
    end
  end

  describe 'metrics calculation methods' do
    before do
      stub_env(base_env_vars.merge('PREDICTIVE_TESTS_CALCULATE_METRICS' => 'true'))
    end

    describe '#load_crystalball_mapping' do
      it 'loads valid JSON mapping' do
        mapping_data = { 'app/models/user.rb' => [user_spec] }

        with_temp_file(JSON.dump(mapping_data)) do |file_path|
          instance.instance_variable_set(:@crystalball_mapping_path, file_path)
          result = instance.send(:load_crystalball_mapping)
          expect(result).to eq(mapping_data)
        end
      end

      it 'returns empty hash for invalid JSON' do
        with_temp_file('invalid json') do |file_path|
          instance.instance_variable_set(:@crystalball_mapping_path, file_path)
          result = instance.send(:load_crystalball_mapping)
          expect(result).to eq({})
        end
      end

      it 'returns empty hash for non-existent file' do
        instance.instance_variable_set(:@crystalball_mapping_path, '/non/existent/mapping.json')
        result = instance.send(:load_crystalball_mapping)
        expect(result).to eq({})
      end
    end

    describe '#safe_divide' do
      it 'performs division and rounds to 2 decimal places' do
        expect(instance.send(:safe_divide, 1, 3)).to eq(0.3333)
        expect(instance.send(:safe_divide, 10, 5)).to eq(2.0)
      end

      it 'returns default value when denominator is zero' do
        expect(instance.send(:safe_divide, 10, 0, 0.5)).to eq(0.5)
      end

      it 'returns method default when denominator is zero and no default provided' do
        expect(instance.send(:safe_divide, 10, 0)).to eq(0.0)
      end
    end

    describe '#calculate_metrics_data' do
      let(:sample_data) do
        {
          changed_files: ['app/models/user.rb', 'app/models/todo.rb'],
          selected_tests: [user_spec, todo_spec, integration_spec],
          failed_tests: [user_spec, 'spec/models/project_spec.rb'],
          crystalball_mapping: {
            'app/models/user.rb' => [user_spec, integration_spec],
            'app/models/todo.rb' => [todo_spec],
            'app/models/project.rb' => ['spec/models/project_spec.rb']
          }
        }
      end

      it 'calculates comprehensive metrics' do
        result = instance.send(:calculate_metrics_data,
          sample_data[:changed_files],
          sample_data[:selected_tests],
          sample_data[:failed_tests],
          sample_data[:crystalball_mapping])

        expect(result).to include(:timestamp, :strategy, :core_metrics, :mapping_metrics)

        core_metrics = result[:core_metrics]
        expect(core_metrics[:changed_files_count]).to eq(2)
        expect(core_metrics[:predicted_tests_count]).to eq(3)
        expect(core_metrics[:failed_tests_count]).to eq(2)
        # only user_spec overlaps
        expect(core_metrics[:correctly_predicted_failing_tests]).to eq(1)
        # project_spec is missed
        expect(core_metrics[:missed_failing_tests]).to eq(1)
        expect(core_metrics[:test_selection_accuracy]).to eq(0.5)
        expect(core_metrics[:failure_miss_rate]).to eq(0.5)
        expect(core_metrics[:changed_files_mapped_ratio]).to eq(1.0)

        mapping_metrics = result[:mapping_metrics]
        # unique tests from crystalball mapping
        expect(mapping_metrics[:total_tests_in_mapping]).to eq(4)
        # tests from crystalball based on changed files
        expect(mapping_metrics[:tests_selected_by_crystalball]).to eq(3)
        expect(mapping_metrics[:crystalball_test_selection_ratio]).to eq(1.0)
      end
    end

    describe 'crystalball mapping methods' do
      let(:sample_mapping) do
        {
          'app/models/user.rb' => [user_spec, integration_spec],
          'app/models/todo.rb' => [todo_spec],
          'app/models/project.rb' => [user_spec] # duplicate test
        }
      end

      describe '#get_tests_selected_by_crystalball' do
        it 'returns unique tests from crystalball mapping for changed files' do
          changed_files = ['app/models/user.rb', 'app/models/todo.rb']
          result = instance.send(:get_tests_selected_by_crystalball, changed_files, sample_mapping)

          expect(result).to be_a(Set)
          expect(result.to_a).to match_array([user_spec, integration_spec, todo_spec])
        end

        it 'handles files not in mapping' do
          changed_files = ['app/models/user.rb', 'app/models/unknown.rb']
          result = instance.send(:get_tests_selected_by_crystalball, changed_files, sample_mapping)

          expect(result.size).to eq(2)
        end
      end

      describe '#get_all_tests_from_mapping' do
        it 'returns all unique tests from the mapping' do
          result = instance.send(:get_all_tests_from_mapping, sample_mapping)

          expect(result).to be_a(Set)
          expect(result.to_a).to match_array([user_spec, integration_spec, todo_spec])
        end
      end

      describe '#count_changed_files_in_mapping' do
        it 'counts changed files that have tests in the mapping' do
          changed_files = ['app/models/user.rb', 'app/models/todo.rb', 'app/models/unknown.rb']
          result = instance.send(:count_changed_files_in_mapping, changed_files, sample_mapping)

          expect(result).to eq(2)
        end

        it 'returns 0 when no changed files have tests' do
          changed_files = ['app/models/unknown.rb', 'app/models/another.rb']
          result = instance.send(:count_changed_files_in_mapping, changed_files, sample_mapping)

          expect(result).to eq(0)
        end
      end
    end
  end

  private

  def with_temp_file(content)
    file = Tempfile.new('test_file')
    file.write(content)
    file.close
    yield(file.path)
  ensure
    file.unlink
  end
end
# rubocop:enable Gitlab/Json
