require "spec_helper"

describe Gitlab::GithubImport::Queue do
  it "sets the Sidekiq options for the worker" do
    worker = Class.new {
      def self.name
        "DummyWorker"
      end

      include ApplicationWorker
      include Gitlab::GithubImport::Queue
    }

    expect(worker.sidekiq_options["queue"]).to eq("github_importer:dummy")
  end
end
