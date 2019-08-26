# frozen_string_literal: true

# Convenient accessor methods for serialized properties tracking changes.
module ServiceProperties
  extend ActiveSupport::Concern

  class_methods do
    # Provide convenient accessor methods for each serialized property.
    #
    # Also keep track of updated properties in a similar way as ActiveModel::Dirty
    def prop_accessor(*args)
      args.each do |arg|
        class_eval %{
        unless method_defined?(arg)
          def #{arg}
            properties['#{arg}']
          end
        end

        def #{arg}=(value)
          self.properties ||= {}
          updated_properties['#{arg}'] = #{arg} unless #{arg}_changed?
          self.properties['#{arg}'] = value
        end

        def #{arg}_changed?
          #{arg}_touched? && #{arg} != #{arg}_was
        end

        def #{arg}_touched?
          updated_properties.include?('#{arg}')
        end

        def #{arg}_was
          updated_properties['#{arg}']
        end
        }
      end
    end

    # Provide convenient boolean accessor methods for each serialized property.
    #
    # See also #prop_accessor
    def boolean_accessor(*args)
      prop_accessor(*args)

      args.each do |arg|
        class_eval %{
        def #{arg}?
          # '!!' is used because nil or empty string is converted to nil
          !!ActiveModel::Type::Boolean.new.cast(#{arg})
        end
        }
      end
    end
  end

  # Returns a hash of the properties that have been assigned a new value since last save,
  # indicating their original values (attr => original value).
  # ActiveRecord does not provide a mechanism to track changes in serialized keys,
  # so we need a specific implementation for service properties.
  # This allows to track changes to properties set with the accessor methods,
  # but not direct manipulation of properties hash.
  def updated_properties
    @updated_properties ||= ActiveSupport::HashWithIndifferentAccess.new
  end

  private :updated_properties

  def reset_updated_properties
    @updated_properties = nil
  end
end
