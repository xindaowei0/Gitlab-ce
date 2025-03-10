# frozen_string_literal: true

module WebIde
  module Settings
    class ExtensionMarketplaceGenerator
      include Messages

      # @param [Hash] context
      # @return [Hash]
      def self.generate(context)
        return context unless context.fetch(:requested_setting_names).include?(:vscode_extension_marketplace)

        context[:settings][:vscode_extension_marketplace] = extension_marketplace_from_application_settings
        context
      end

      # @param [User, nil] user
      # @param [Boolean, nil] flag_enabled
      # @return [Hash]
      def self.extension_marketplace_from_application_settings
        unless Feature.enabled(:vscode_extension_marketplace_settings)
          return ::WebIde::ExtensionMarketplacePreset.open_vsx.values
        end

        settings = Gitlab::CurrentSettings.vscode_extensions_marketplace
        preset_key = settings.fetch("preset", ::WebIde::ExtensionsMarketplacePreset.open_vsx.key)

        if preset_key == ::WebIde::ExtensionsMarketplacePreset::CUSTOM_KEY
          settings.fetch("custom_values")
        else 
          preset = ::WebIde::ExtensionsMarketplacePreset.all.find { |x| x.key == preset_key }
          preset&.values
        end
      end

      private_class_method :extension_marketplace_from_application_settings
    end
  end
end

WebIde::Settings::ExtensionsGalleryMetadataGenerator.prepend_mod
