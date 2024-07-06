# frozen_string_literal: true

require_relative "../web_ide_fast_spec_helper"

RSpec.describe WebIde::Settings::PublicApi, :web_ide_fast, feature_category: :web_ide do
  subject(:settings_module) { WebIde::Settings }

  before do
    allow(WebIde::Settings::Main).to receive(:get_settings).with({ options: {} }).and_return(response_hash)
  end

  context "when successful" do
    let(:response_hash) { { settings: { some_setting: 42 }, status: :success } }

    describe "get" do
      context "when passed a valid setting name" do
        it "returns the setting context" do
          expect(settings_module.get(:some_setting)).to eq(42)
        end
      end

      context "when passed options" do
        let(:options) { { some_options_key: true } }

        it "passes along the options and returns the setting context" do
          expect(settings_module::Main).to receive(:get_settings).with({ options: options }).and_return(response_hash)
          expect(settings_module.get(:some_setting, options)).to eq(42)
        end
      end
    end
  end

  context "when unsuccessful" do
    let(:response_hash) { { status: :error, message: :failed } }

    describe "get" do
      context "when passed an invalid setting name" do
        it "raises an exception with a descriptive message" do
          expect { settings_module.get(:invalid_setting_name) }
            .to raise_error("failed")
        end
      end
    end
  end
end
