# frozen_string_literal: true

if Gem::Version.new(AttrEncrypted::Version.string) > "4.2.0"
  raise 'New version of AttrEncrypted detected, please remove or update this patch'
end

module AttrEncrypted
  module Adapters
    module ActiveRecord
      module InstanceMethodsPatch
        # Prevent attr_encrypted from defining virtual accessors for encryption
        # data when the code and schema are out of sync. See this issue for more
        # details: https://github.com/attr-encrypted/attr_encrypted/issues/332
        def attribute_instance_methods_as_symbols_available?
          false
        end
      end
    end
  end
end

ActiveSupport.on_load(:active_record) do
  extend AttrEncrypted::Adapters::ActiveRecord::InstanceMethodsPatch
end
