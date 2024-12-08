# frozen_string_literal: true

module WebIde
  class ExtensionsMarketplacePreset
    CUSTOM_KEY = "custom"

    def self.all
      [open_vsx]
    end

    def self.open_vsx
      new(
        "open_vsx",
        s_("ExtensionsMarketplace|Open VSX"),
        service_url: "https://open-vsx.org/vscode/gallery",
        item_url: "https://open-vsx.org/vscode/item",
        resource_url_template: "https://open-vsx.org/vscode/asset/{publisher}/{name}/{version}/Microsoft.VisualStudio.Code.WebResources/{path}"
      )
    end

    def initialize(key, name, service_url:, item_url:, resource_url_template:)
      @key = key
      @name = name
      @values = {
        service_url: service_url,
        item_url: item_url,
        resource_url_template: resource_url_template
      }.freeze
    end

    attr_reader :key, :name, :values

    def to_h
      {
        key: key,
        name: name,
        values: values
      }
    end
  end
end
