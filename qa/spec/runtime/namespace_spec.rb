# frozen_string_literal: true

RSpec.describe QA::Runtime::Namespace do
  include QA::Support::Helpers::StubEnv

  let!(:time) { described_class.time.strftime('%Y-%m-%d-%H-%M-%S') }
  let(:group_pattern) { /qa-test-#{time}-[a-f0-9]{16}/ }

  before(:context) do
    described_class.instance_variable_set(:@time, nil)
  end

  describe '.name' do
    it "returns unique name with predefined pattern" do
      expect(described_class.name).to match(group_pattern)
    end
  end

  describe '.path' do
    before do
      allow(QA::Runtime::Scenario).to receive(:gitlab_address).and_return(address)
    end

    context "when running on dot com" do
      let(:address) { "https://staging.gitlab.com" }

      it "returns day specific sandbox name" do
        expect(described_class.path).to match(%r{gitlab-qa-sandbox-group-#{Time.now.wday + 1}/#{group_pattern}})
      end
    end

    context "when not running on dot com" do
      let(:address) { "https://gitlab.test" }

      it "returns unique sandbox name" do
        expect(described_class.path).to match(%r{gitlab-qa-sandbox-group-#{time}-[a-f0-9]{16}/#{group_pattern}})
      end
    end
  end
end
