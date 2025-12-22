# frozen_string_literal: true

module WorkItems
  module SavedViews
    class FilterNormalizerService < FilterBaseService
      include ::API::Concerns::Milestones::GroupProjectParams

      attr_reader :normalized_filters

      def initialize(filter_data:, container:, current_user:)
        @filters = filter_data.to_h
        @container = container
        @current_user = current_user
        @normalized_filters = {}
      end

      # Overridden in EE
      def execute
        normalize_static_filters

        normalize_usernames(:assignee_usernames, :assignee_ids)
        normalize_author_username
        normalize_label_names
        normalize_attribute(:milestone_title, :milestone_ids, method: :find_milestone_ids)
        normalize_attribute(:release_tag, :release_ids, method: :find_release_ids,
          condition: -> { container.is_a?(Project) })

        normalize_simple_id(:crm_contact_id)
        normalize_simple_id(:crm_organization_id)
        normalize_full_path

        normalize_hierarchy

        ServiceResponse.success(payload: normalized_filters)
      end

      private

      def normalize_static_filters
        normalized_filters.merge!(filters.slice(*self.class.static_filters))

        return unless filters[:not]

        normalized_filters[:not] ||= {}
        normalized_filters[:not].merge!(filters[:not].slice(*self.class.static_negated_filters))
      end

      def normalize_usernames(input_key, output_key)
        normalize_with_context(input_key, output_key) do |usernames|
          User.by_username(usernames).map(&:id)
        end
      end

      # Normalize attributes with a custom finder method
      def normalize_attribute(input_key, output_key, method: nil, condition: nil)
        return if condition && !condition.call

        normalize_with_context(input_key, output_key) do |values|
          if block_given?
            yield values
          elsif method
            case method
            when :find_label_ids then find_label_ids(values)
            when :find_milestone_ids then find_milestone_ids(values)
            when :find_release_ids then find_release_ids(values)
            else
              raise ArgumentError, "Unknown normalization method: #{method}"
            end
          else
            raise ArgumentError, "Must provide either method: or a block"
          end
        end
      end

      # Normalize an attribute, and if applicable, it's negation (NOT) and union (OR)
      def normalize_with_context(input_key, output_key)
        normalized_filters[output_key] = yield(filters[input_key]) if filters[input_key]

        # Negated context
        if filters.dig(:not, input_key)
          normalized_filters[:not] ||= {}
          normalized_filters[:not][output_key] = yield(filters[:not][input_key])
        end

        # Unioned context (OR)
        return unless filters.dig(:or, input_key)

        normalized_filters[:or] ||= {}
        normalized_filters[:or][output_key] = yield(filters[:or][input_key])
      end

      def normalize_simple_id(key)
        return unless filters[key]

        normalized_filters[key] = filters[key]
      end

      def find_label_ids(label_names)
        root_namespace = container.root_ancestor
        descendant_ids = root_namespace.self_and_descendant_ids

        # rubocop: disable CodeReuse/ActiveRecord -- TODO - move to model scope?
        group_labels = Label.where(type: 'GroupLabel', group_id: descendant_ids).with_title(label_names)
        project_labels = Label.where(
          type: 'ProjectLabel',
          project_id: Project.in_namespace(descendant_ids).select(:id)
        ).with_title(label_names)
        # rubocop: enable CodeReuse/ActiveRecord

        Label.from_union([group_labels, project_labels], remove_duplicates: false)
             .without_order
             .map(&:id)
      end

      def find_milestone_ids(titles)
        finder_params = { title: titles }
        milestones_finder_params = if container.is_a?(Project)
                                     finder_params.merge(project_finder_params(container, { include_ancestors: true }))
                                   else
                                     finder_params.merge(group_finder_params(container,
                                       { include_ancestors: true, include_descendants: true }))
                                   end

        MilestonesFinder.new(params: milestones_finder_params).execute.map(&:id)
      end

      def find_release_ids(tags)
        ReleasesFinder.new(container, current_user, tag: tags).execute.map(&:id)
      end

      def normalize_full_path
        return unless filters[:full_path]

        found_routable = Routable.find_by_full_path(filters[:full_path])
        normalized_filters[:routable_id] = found_routable.id if found_routable
      end

      def normalize_hierarchy
        return unless filters[:hierarchy_filters]

        hierarchy_filters = filters[:hierarchy_filters].to_h
        normalized_hierarchy = {}

        if hierarchy_filters[:parent_ids].present?
          parent_gids = hierarchy_filters[:parent_ids]
          parent_ids = parent_gids.filter_map { |gid| GlobalID.parse(gid)&.model_id }

          normalized_hierarchy[:work_item_parent_ids] = parent_ids if parent_ids.any?
        end

        if hierarchy_filters[:parent_wildcard_id].present?
          normalized_hierarchy[:parent_wildcard_id] = hierarchy_filters[:parent_wildcard_id]
        end

        if hierarchy_filters.key?(:include_descendant_work_items)
          normalized_hierarchy[:include_descendant_work_items] = hierarchy_filters[:include_descendant_work_items]
        end

        normalized_filters[:hierarchy_filters] = normalized_hierarchy if normalized_hierarchy.any?
      end

      def normalize_author_username
        # Author is passed differently in the GQL depending on the context (negated / unioned)
        normalize_with_context(:author_username, :author_ids) do |username_or_usernames|
          usernames = Array.wrap(username_or_usernames)
          User.by_username(usernames).map(&:id)
        end

        return unless filters.dig(:or, :author_usernames)

        normalized_filters[:or] ||= {}
        normalized_filters[:or][:author_ids] = User.by_username(filters[:or][:author_usernames]).map(&:id)
      end

      def normalize_label_names
        # Label is passed differently in the GQL depending on the context (negated / unioned)
        normalize_with_context(:label_name, :label_ids) do |label_name_or_names|
          label_names = Array.wrap(label_name_or_names)
          find_label_ids(label_names)
        end

        return unless filters.dig(:or, :label_names)

        normalized_filters[:or] ||= {}
        normalized_filters[:or][:label_ids] = find_label_ids(filters[:or][:label_names])
      end
    end
  end
end

WorkItems::SavedViews::FilterNormalizerService.prepend_mod
