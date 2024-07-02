# frozen_string_literal: true

module WebIde
  module Settings
    # The PublicApi module is the public interface that callers can use to retrieve settings values.
    #
    # It is extended in the WebIde::Settings module, which makes all of its methods available to
    # be called directly on the WebIde::Settings module.
    #
    # It encapsulates the error handling and transformation of the "ServiceResponse" type structure returned by
    # WebIde::Settings::Main.get_settings
    module PublicApi
      # @param [Symbol] setting_name
      # @param [Hash] options
      # @return [Object]
      # @raise [RuntimeError]
      def get(setting_name, options = {})
        raise "Setting name must be a Symbol" unless setting_name.is_a?(Symbol)

        response_hash = WebIde::Settings::Main.get_settings({ options: options })

        raise response_hash.fetch(:message).to_s if response_hash.fetch(:status) == :error

        settings = response_hash.fetch(:settings)

        is_valid_setting_name = settings.key?(setting_name)
        raise "Unsupported Web IDE setting name: '#{setting_name}'" unless is_valid_setting_name

        settings.fetch(setting_name)
      end
    end
  end
end
