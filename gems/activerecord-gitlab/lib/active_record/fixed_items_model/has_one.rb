# frozen_string_literal: true

module ActiveRecord
  module FixedItemsModel
    # Realizes a has one association with a fixed items model.
    #
    # See ActiveRecord::FixedItemsModel::Model for reference
    # for such a fixed items model.
    #
    # A minimal example is:
    #
    # class MyModel < ApplicationRecord
    #   include ActiveRecord::FixedItemsModel::HasOne
    #
    #   belongs_to_fixed_items :static_model, fixed_items_class: StaticModel
    # end
    #
    # Usage:
    #
    # m = MyModel.last
    # m.static_model # Returns fixed items model instance
    # m.static_model = StaticModel.find(1)
    # m.static_model_id = 1 # still possible
    # m.static_model? # Bool
    #
    module HasOne
      extend ActiveSupport::Concern

      class_methods do
        def belongs_to_fixed_items(association_name, fixed_items_class:, foreign_key: nil)
          foreign_key ||= "#{association_name}_id"

          # Getter method
          define_method(association_name) do
            @cached_static_associations ||= {}
            @cached_static_associations[association_name] ||= begin
              # Foreign key is static and defined in code, so controlled.
              # rubocop:disable GitlabSecurity/PublicSend -- Reason above
              static_id = send(foreign_key)
              # rubocop:enable GitlabSecurity/PublicSend
              fixed_items_class.find(static_id) if static_id
            end
          end

          # Setter method
          define_method(:"#{association_name}=") do |static_object|
            @cached_static_associations = nil
            # Foreign key is static and defined in code, so controlled.
            # rubocop:disable GitlabSecurity/PublicSend -- Reason above
            send(:"#{foreign_key}=", static_object&.id)
            # rubocop:enable GitlabSecurity/PublicSend
          end

          # Query method
          define_method(:"#{association_name}?") do
            # Foreign key is static and defined in code, so controlled.
            # rubocop:disable GitlabSecurity/PublicSend -- Reason above
            send(foreign_key).present?
            # rubocop:enable GitlabSecurity/PublicSend
          end

          # Clear cache on reset
          after_reset = instance_method(:reset)
          define_method(:reset) do |*args|
            @cached_static_associations = nil
            after_reset.bind_call(self, *args)
          end
        end
      end
    end
  end
end
