# frozen_string_literal: true

module QA
  module Tools
    module Ci
      class PipelineCreator
        # Supported pipeline types
        # These are only values permitted in scenario class pipeline mappings
        #
        # @return [Array]
        SUPPORTED_PIPELINES = %i[test_on_cng test_on_gdk test_on_omnibus test_on_omnibus_nightly].freeze

        # Runtime target in seconds for single job execution
        # Additional 5 minutes are added to account for CI job setup time
        #
        # @return [Float]
        RUNTIME_TARGET = ((12 * 60) + 300).to_f

        # Additional coefficient to apply for parallel jobs calculation for fine tuning job count in specific pipeline:
        #  * jobs use parallel_tests to parallelize tests
        #  * tests are running slower than other environments (the case with test-on-gdk)
        #  * environment build is faster, so test jobs can be slower
        #  * pipeline does not run in merge requests, so less CI load with fewer slower jobs is acceptable
        # @return [Hash]
        RUNTIME_COEFFICIENT = {
          test_on_cng: 0.6, # cng supports parallel_tests, so less jobs are needed to retain target runtime
          test_on_gdk: 0.9, # gdk is much faster to build so having less parallel jobs is acceptable
          test_on_omnibus: 1.0,
          test_on_gitlab_nightly: 1.0
        }.freeze

        PARALLEL_KEYWORD_PATTERN = /^(\s*parallel:) \d+$/
        RULES_KEYWORD_PATTERN = /^(\s*rules:)$/
        PROJECT_ROOT = File.expand_path("../", Runtime::Path.qa_root)
        NOOP_PIPELINE = File.join(File.join(PROJECT_ROOT, ".gitlab", "ci"), "_skip.yml")

        # @param scenario_examples [Hash<Class, Array<Hash>>] executable examples for each scenario class
        # @param pipeline_path [String] path for generated pipeline files
        # @param env [Hash] environment configuration for generated pipelines
        # @return [void]
        def initialize(scenario_examples, pipeline_path: "tmp", env: {}, logger: Runtime::Logger.logger)
          @scenario_examples = scenario_examples
          @pipeline_path = pipeline_path
          @env = env
          @logger = logger
        end

        # Generate E2E test pipelines yaml files
        #
        # @return [void]
        def create
          logger.info("Creating E2E test pipeline definitions")
          updated_pipeline_definitions.each do |type, yaml|
            File.write(generated_yml_file_name(type), "#{yaml}\n#{variables_section}\n")
          end
        end

        # Create noop pipeline definitions for each supported pipeline type
        #
        # @return [void]
        def create_noop
          logger.info("Creating noop E2E test pipeline definitions")
          SUPPORTED_PIPELINES.each { |type| FileUtils.cp(NOOP_PIPELINE, generated_yml_file_name(type)) }
        end

        private

        # @return [Hash<Class, Array<String>]
        attr_reader :scenario_examples

        # @return [String] path for generated pipeline definition files
        attr_reader :pipeline_path

        # @return [Hash<String, Object>]
        attr_reader :env

        # @return [Logger]
        attr_reader :logger

        # Example runtimes of all executed tests
        #
        # @return [Hash<String, Number>]
        def example_runtimes
          @example_runtimes ||= JSON.load_file(Support::KnapsackReport::RUNTIME_REPORT)
        end

        # Path for ci configuration files
        #
        # @return [String]
        def ci_files_path
          @ci_files_path ||= if ENV["CI_PROJECT_NAMESPACE"] == "gitlab-cn"
                               File.join(PROJECT_ROOT, "jh", ".gitlab", "ci")
                             else
                               File.join(PROJECT_ROOT, ".gitlab", "ci")
                             end
        end

        # Pipeline definitions
        #
        # @return [Hash<Symbol, String>]
        def pipeline_definitions
          @pipeline_definitions ||= SUPPORTED_PIPELINES.index_with do |pipeline_type|
            File.read(File.join(ci_files_path, pipeline_type.to_s.tr("_", "-"), "main.gitlab-ci.yml"))
          end
        end

        # File name for generated pipeline definition file
        #
        # @param pipeline_type [Symbol]
        # @return [String]
        def generated_yml_file_name(pipeline_type)
          File.join(pipeline_path, "#{pipeline_type.to_s.tr('_', '-')}-pipeline.yml")
        end

        # Pipeline rule to skip job execution
        #
        # @return [String]
        def rule_never
          "rules:\n  - when: never\n"
        end

        # Pipeline rule to always execute job
        #
        # @return [String]
        def rule_always
          "rules:\n  - when: always\n"
        end

        # Additional variables section for generated pipeline
        #
        # @return [String]
        def variables_section
          @pipeline_variables ||= "variables:\n".then do |variables|
            vars = {
              "GITLAB_SEMVER_VERSION" => File.read(File.join(PROJECT_ROOT, "VERSION")),
              "FEATURE_FLAGS" => env["QA_FEATURE_FLAGS"],
              "QA_TESTS" => env["QA_TESTS"],
              "KNAPSACK_TEST_FILE_PATTERN" => env["KNAPSACK_TEST_FILE_PATTERN"]
            }.compact.map { |k, v| "  #{k}: \"#{v}\"" }.join("\n")

            "#{variables}#{vars}"
          end
        end

        # Total runtime value for each scenario that has pipeline mapping defined
        #
        # @return [Hash<Class, Number>]
        def scenario_runtimes
          scenario_examples.each_with_object(Hash.new { |hsh, key| hsh[key] = 0 }) do |(scenario, examples), runtimes|
            next unless scenario.pipeline_mapping

            executable_examples = examples.reject { |example| example[:status] == "pending" }
            # set runtime to 0 if particular scenario would skip all tests
            next runtimes[scenario] = 0 if executable_examples.empty?

            # Sum total runtime for all examples in scenario
            # Default to small value if runtimes report has no value for particular example
            # in order to not skip scenario entirely if report simply hasn't runtime data yet
            executable_examples.each { |example| runtimes[scenario] += example_runtimes[example[:id]] || 0.01 }
          end
        end

        # Pipeline job runtimes
        #
        # Hash with pipeline type as key and array of runtimes for each job running within that pipeline
        #
        # @return [Hash<Symbol, Array<Hash>]
        def pipeline_job_runtimes
          scenario_runtimes.each_with_object(Hash.new { |hsh, key| hsh[key] = [] }) do |(scenario, runtime), runtimes|
            scenario.pipeline_mapping.each do |pipeline_type, jobs|
              unless SUPPORTED_PIPELINES.include?(pipeline_type)
                raise "Scenario class '#{scenario}' contains unsupported pipeline type '#{pipeline_type}'"
              end

              runtimes[pipeline_type].push(*jobs.map { |job| { name: job, runtime: runtime } })
            end
          end
        end

        # Updated pipeline yml files
        #
        # @return [Hash<Symbol, String>]
        def updated_pipeline_definitions
          pipeline_job_runtimes.each_with_object({}) do |(pipeline_type, jobs), definitions|
            logger.info("Processing pipeline '#{pipeline_type}'")
            definitions[pipeline_type] = jobs.reduce(pipeline_definitions[pipeline_type]) do |pipeline_yml, job|
              runtime_min = (job[:runtime] / 60).ceil
              logger.info("  Updating job '#{job[:name]}' job based on total runtime of '#{runtime_min}' minutes")
              set_job_parallel(job[:name], job[:runtime], pipeline_yml, pipeline_type)
            end
          end
        end

        # Update job definition in pipeline yml with correct parallel jobs count and return updated pipeline definition
        #
        # @param job_name [String]
        # @param job_runtime [Number]
        # @param pipeline_yml [String]
        # @param pipeline_type [Symbol]
        # @return [String]
        def set_job_parallel(job_name, job_runtime, pipeline_yml, pipeline_type)
          job_definition = job_definition(job_name, pipeline_yml)

          raise "Job definition not found for job '#{job_name}'" unless job_definition
          raise "Managed job '#{job_name}' must not define custom rules" if job_definition.match?(RULES_KEYWORD_PATTERN)

          if job_runtime == 0
            logger.info("  skipping job due to 0 runtime")
            return pipeline_yml.sub(job_definition, "#{job_definition}  #{rule_never}")
          end

          parallel = calculate_parallel_jobs_count(job_runtime, pipeline_type)
          logger.info("  setting job parallel count to '#{parallel}'")

          updated_job = if job_definition.match?(PARALLEL_KEYWORD_PATTERN)
                          job_definition.sub(PARALLEL_KEYWORD_PATTERN, "\\1 #{parallel}")
                        else
                          "#{job_definition}  parallel: #{parallel}\n"
                        end

          pipeline_yml.sub(job_definition, "#{updated_job}  #{rule_always}")
        end

        # Calculate needed parallel job count
        #
        # @param job_runtime [Number]
        # @param pipeline_type [Symbol]
        # @return [Integer]
        def calculate_parallel_jobs_count(job_runtime, pipeline_type)
          (job_runtime / RUNTIME_TARGET * RUNTIME_COEFFICIENT.fetch(pipeline_type, 1.0)).ceil
        end

        # Get job definition from pipeline yaml
        #
        # @param job_name [String]
        # @param pipeline_yml [String]
        # @return [String, nil]
        def job_definition(job_name, pipeline_yml)
          pipeline_yml.match(/^#{job_name}:\n(?:\s{2}.*\n)+/)&.[](0)
        end
      end
    end
  end
end
