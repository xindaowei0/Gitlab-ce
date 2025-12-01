# frozen_string_literal: true

module WorkItems
  # The idea of this class is to have a single place where we lookup the set of
  # types for a given namespace.
  #
  # The result will be:
  # a) only system defined types
  # b) a mixture of system-defined and custom types (when only a handful of types have been modified)
  # c) only custom types (when all have been modified)
  #
  # So we need this logic in several places. In my mind it makes sense to concentrate the app logic in a single place.
  # We can also merge this logic into the app/models/work_items/types_filter.rb, but I wanted to keep it simple for now.
  # The concrete implementation can weigh in on all the different aspects involved!
  class TypeProvider
    include Gitlab::Utils::StrongMemoize

    def initialize(namespace = nil)
      @namespace = namespace
    end

    # Returns all effective types for this namespace.
    # Custom types override system-defined types with the same base type.
    def all
      return WorkItems::SystemDefined::Type.all unless @namespace

      overridden_system_type_ids = custom_types_by_system_type_id.keys

      system_types.reject { |type| overridden_system_type_ids.include?(type.id) } + custom_types
    end

    # Find a type by its ID.
    # For system-defined types, checks if there's a custom override.
    def find(id)
      return WorkItems::SystemDefined::Type.find(id) unless @namespace

      # In the future also check for real custom ids.
      custom_types_by_system_type_id[id] || WorkItems::SystemDefined::Type.find(id)
    end

    # TODO: Find the service desk type for the namespace
    def service_desk_type
    end

    # TODO: FInd the incident type for the namespace
    def incident_type
    end

    # Returns only custom types for this namespace
    # TODO: Write to some request cache maybe? This is not efficient right now. See details below.
    #   The lookup table case might also work here.
    def custom_types
      WorkItems::Custom::Type.for_namespace(@namespace).order_by_name_asc
    end
    strong_memoize_attr :custom_types

    # Returns only system-defined types allowed for this namespace
    def system_types
      # TODO: Boil it down to allowed types based on license and feature flag state.
      # allowed_type_keys = WorkItems::TypesFilter.new(container: @namespace).allowed_types

      # allowed_type_keys.filter_map do |type_key|
      #   WorkItems::SystemDefined::Type[type_key]
      # end
      WorkItems::SystemDefined::Type.all
    end
    strong_memoize_attr :system_types

    private

    # Returns a hash mapping system_defined_type_id => custom_type
    def custom_types_by_system_type_id
      # Put it somewhere for the duration of the request so we don't fetch custom types for the namespace
      # over and over again.
      # Other caching strategies include:
      # a) use query cache and don't prepare this lookup table
      # b) use this request store
      # c) use a more permanent cache that invalidates when a type is changed (likely most performant)
      Gitlab::SafeRequestStore.fetch("custom_types_by_system_type_id_#{@namespace_id}") do
        custom_types.each_with_object({}) do |custom_type, hash|
          next unless custom_type.converted_from_system_defined_type_identifier

          hash[custom_type.converted_from_system_defined_type_identifier] = custom_type
        end
      end
    end
    strong_memoize_attr :custom_types_by_system_type_id
  end
end
