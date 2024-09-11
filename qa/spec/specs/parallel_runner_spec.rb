# frozen_string_literal: true

RSpec.describe QA::Specs::ParallelRunner do
  include QA::Support::Helpers::StubEnv

  subject(:runner) { described_class }

  let(:parallel_tests) { instance_double(ParallelTests::CLI, run: nil) }
  let(:parallel_count) { "4" }
  let(:default_args) do
    [
      "--type", "rspec",
      "-n", parallel_count,
      "--serialize-stdout",
      "--combine-stderr",
      "--first-is-1"
    ]
  end

  before do
    allow(ParallelTests::CLI).to receive(:new).and_return(parallel_tests)
    allow(Concurrent).to receive(:physical_processor_count).and_return(4)

    allow(QA::Runtime::Browser).to receive(:configure!)
    allow(QA::Runtime::Release).to receive(:perform_before_hooks)
    allow(ENV).to receive(:store)

    stub_env("QA_GITLAB_URL", "http://127.0.0.1:3000")
  end

  it "runs cli without additional rspec args" do
    runner.run([])

    expect(parallel_tests).to have_received(:run).with(default_args)
  end

  it "runs cli with additional rspec args" do
    runner.run(["qa/specs/features/api", "--force-color"])

    expect(parallel_tests).to have_received(:run).with([
      *default_args,
      "--", "--force-color",
      "--", "qa/specs/features/api"
    ])
  end

  it "sets environment variables" do
    runner.run([])

    expect(ENV).to have_received(:store).with("NO_KNAPSACK", "true")
    expect(ENV).to have_received(:store).with("QA_PARALLEL_RUN", "true")
  end

  it "performs global setup" do
    runner.run([])

    expect(QA::Runtime::Browser).to have_received(:configure!)
    expect(QA::Runtime::Release).to have_received(:perform_before_hooks)
  end

  context "with parallel count set via environment variable" do
    let(:parallel_count) { "6" }

    before do
      stub_env("QA_PARALLEL_TEST_COUNT", parallel_count)
    end

    it "correctly sets parallel process count" do
      runner.run([])

      expect(parallel_tests).to have_received(:run).with(default_args)
    end
  end

  context "with QA_GITLAB_URL not set" do
    before do
      stub_env("QA_GITLAB_URL", nil)

      QA::Support::GitlabAddress.instance_variable_set(:@initialized, nil)
    end

    after do
      QA::Support::GitlabAddress.instance_variable_set(:@initialized, nil)
    end

    it "sets QA_GITLAB_URL variable for subprocess" do
      runner.run([])

      expect(ENV).to have_received(:store).with("QA_GITLAB_URL", "http://127.0.0.1:3000")
    end
  end
end
