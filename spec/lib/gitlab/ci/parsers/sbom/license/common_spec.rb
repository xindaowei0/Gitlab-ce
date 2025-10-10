# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Ci::Parsers::Sbom::License::Common, feature_category: :dependency_management do
  let(:data) do
    {
      "license" => {
        "id" => "EPL-2.0"
      }
    }
  end

  shared_examples 'with license id' do
    it "sets the expected values" do
      is_expected.to be_kind_of(::Gitlab::Ci::Reports::Sbom::License)

      expect(license.spdx_identifier).to eq("EPL-2.0")
    end
  end

  describe '.parse' do
    subject(:license) { described_class.parse(data) }

    it_behaves_like 'with license id'
  end

  describe "#parse" do
    subject(:license) { described_class.new(data).parse }

    it_behaves_like 'with license id'

    context "when license is not present" do
      let(:data) { {} }

      it "returns nil" do
        is_expected.to be_nil
      end
    end

    context "when the license does not have id" do
      let(:data) do
        {
          "license" => {
            "url" => "https://example.com/license.txt"
          }
        }
      end

      it "returns nil" do
        is_expected.to be_nil
      end
    end
  end
end
