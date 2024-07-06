# frozen_string_literal: true

require 'spec_helper'

RSpec.describe ::WebIde::Settings, feature_category: :web_ide do # rubocop:disable RSpec/FilePath -- Not sure why this is being flagged
  subject(:settings_module) { described_class }

  context "when there is no override" do
    before do
      # Ensure the test doesn't fail if the setting's env var happens to be set in current environment
      stub_env("GITLAB_WEB_IDE_VSCODE_EXTENSIONS_GALLERY", nil)
    end

    it "uses default value" do
      expect(settings_module.get(:vscode_extensions_gallery)).to eq(
        {
          service_url: "https://open-vsx.org/vscode/gallery",
          item_url: "https://open-vsx.org/vscode/item",
          resource_url_template: "https://open-vsx.org/vscode/unpkg/{publisher}/{name}/{version}/{path}",
          control_url: "",
          nls_base_url: "",
          publisher_url: ""
        }
      )
    end
  end

  context "when there is an env var override" do
    before do
      stub_env("GITLAB_WEB_IDE_VSCODE_EXTENSIONS_GALLERY",
        '{"service_url":"https://OVERRIDE.org/vscode/gallery",' \
          '"item_url":"https://OVERRIDE.org/vscode/item",' \
          '"resource_url_template":"https://OVERRIDE.org/vscode/unpkg/{publisher}/{name}/{version}/{path}"}'
      )
    end

    it "uses the env var override value and casts it" do
      expect(settings_module.get(:vscode_extensions_gallery)).to eq(
        {
          service_url: "https://OVERRIDE.org/vscode/gallery",
          item_url: "https://OVERRIDE.org/vscode/item",
          resource_url_template: "https://OVERRIDE.org/vscode/unpkg/{publisher}/{name}/{version}/{path}"
        }
      )
    end
  end

  context "when passed an invalid setting name" do
    it "uses default value" do
      expect { settings_module.get(:invalid_setting_name) }
        .to raise_error("Unsupported Web IDE setting name: 'invalid_setting_name'")
    end
  end

  context "for vscode_extensions_gallery setting" do
    subject(:vscode_extensions_gallery_setting) { settings_module.get(:vscode_extensions_gallery) }

    it "uses default value" do
      expected_value = {
        item_url: "https://open-vsx.org/vscode/item",
        resource_url_template: "https://open-vsx.org/vscode/unpkg/{publisher}/{name}/{version}/{path}",
        service_url: "https://open-vsx.org/vscode/gallery",
        control_url: "",
        nls_base_url: "",
        publisher_url: ""
      }

      expect(vscode_extensions_gallery_setting).to eq(expected_value)
    end

    context "when invalid value is set" do
      before do
        stub_env("GITLAB_WEB_IDE_VSCODE_EXTENSIONS_GALLERY", '{"foo":"bar"}')
      end

      it "raises an error" do
        expected_err_msg = "Settings VSCode extensions gallery validation failed: root is missing required keys: " \
          "service_url, item_url, resource_url_template"
        expect { vscode_extensions_gallery_setting }
          .to raise_error(expected_err_msg)
      end
    end
  end

  context "for vscode_extensions_gallery_metadata setting" do
    let_it_be(:user) { create(:user) }
    let_it_be(:options) do
      {
        user: user,
        vscode_extensions_marketplace_feature_flag_enabled: false
      }
    end

    subject(:vscode_extensions_gallery_metadata_setting) do
      settings_module.get(:vscode_extensions_gallery_metadata, options)
    end

    it "uses default value" do
      expected_value = {
        enabled: false,
        disabled_reason: :instance_disabled
      }

      expect(vscode_extensions_gallery_metadata_setting).to eq(expected_value)
    end

    context "when invalid value is set" do
      before do
        stub_env("GITLAB_WEB_IDE_VSCODE_EXTENSIONS_GALLERY_METADATA", '{"foo":"bar"}')
      end

      it "raises an error" do
        expected_err_msg = "Settings VSCode extensions gallery metadata validation failed: " \
          "root is missing required keys: enabled"
        expect { vscode_extensions_gallery_metadata_setting }
          .to raise_error(expected_err_msg)
      end
    end
  end
end
