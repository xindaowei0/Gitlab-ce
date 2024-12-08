# frozen_string_literal: true

module WebIde
  module Settings
    class ExtensionsGalleryGenerator
      include Messages

      # @param [Hash] context
      # @return [Hash]
      def self.generate(context)
        return context unless context.fetch(:requested_setting_names).include?(:vscode_extensions_gallery)

        context[:settings][:vscode_extensions_gallery] = extensions_gallery_from_application_settings
        context
      end

      # @param [User, nil] user
      # @param [Boolean, nil] flag_enabled
      # @return [Hash]
      def self.extensions_gallery_from_application_settings
        settings = Gitlab::CurrentSettings.vscode_extensions_marketplace

        return unless settings&.fetch("enabled", false)

        preset_key = settings.fetch("preset", ::WebIde::ExtensionsMarketplacePreset::CUSTOM_KEY)

        return settings.fetch("custom_values") if preset_key == ::WebIde::ExtensionsMarketplacePreset::CUSTOM_KEY

        preset = ::WebIde::ExtensionsMarketplacePreset.all.find { |x| x.key == preset_key }
        preset&.values
      end

      private_class_method :extensions_gallery_from_application_settings
    end
  end
end

WebIde::Settings::ExtensionsGalleryMetadataGenerator.prepend_mod
