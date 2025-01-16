# frozen_string_literal: true

module GemExtensions
  module ActiveRecord
    module Associations
      module StaticModel
        module HasOne
          extend ActiveSupport::Concern

          class_methods do
            def belongs_to_static(association_name, static_class:, foreign_key: nil)
              foreign_key ||= "#{association_name}_id"

              # Define the getter method
              define_method(association_name) do
                @cached_static_associations ||= {}
                @cached_static_associations[association_name] ||= begin
                  static_id = send(foreign_key)
                  static_class.find(static_id) if static_id
                end
              end

              # Define the setter method
              define_method(:"#{association_name}=") do |static_object|
                @cached_static_associations = nil # Clear cache
                send(:"#{foreign_key}=", static_object&.id)
              end

              # Define the query method
              define_method(:"#{association_name}?") do
                send(foreign_key).present?
              end

              # Clear cache on reload
              after_reload = instance_method(:reload)
              define_method(:reload) do |*args|
                @cached_static_associations = nil
                after_reload.bind_call(self, *args)
              end
            end
          end
        end
      end
    end
  end
end
