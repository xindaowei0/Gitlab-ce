# frozen_string_literal: true

module Packages
  module Npm
    class SearchService < BaseService # rubocop:disable Search/NamespacedClass -- pacakge search services are namespaced
      include ::Packages::FinderHelper

      MAX_PER_PAGE = 250

      def initialize(current_user, project_or_group, options = {})
        @current_user = current_user
        @project_or_group = project_or_group
        @options = options.compact
      end

      def execute
        validate!

        ServiceResponse.success(payload: { packages: packages })
      rescue ArgumentError => e
        ServiceResponse.error(message: e.message)
      end

      private

      attr_reader :current_user, :project_or_group, :options

      def validate!
        raise ArgumentError, 'seaarch term is required' if search_term.blank?
        raise ArgumentError, 'negative size' if per_page.to_i < 0
        raise ArgumentError, 'negative from' if padding.to_i < 0
      end

      def packages
        ::Packages::Package
          .select('DISTINCT ON (name) packages_packages.*')
          .for_projects(projects)
          .npm
          .installable
          .search_by_name(search_term)
          .order(:name, created_at: :desc) # rubocop:disable CodeReuse/ActiveRecord -- we need to order by name and created_at
          .page(0) # we're using a padding
          .per(per_page)
          .max_paginates_per(MAX_PER_PAGE) # to override the default kaminari max_per_page
          .padding(padding)
      end

      def projects
        case project_or_group
        when ::Project
          project_or_group
        when ::Group
          projects_visible_to_user_including_public_registries(current_user, within_group: project_or_group)
        end
      end

      def search_term
        options[:text]
      end

      def padding
        options[:from]
      end

      def per_page
        options[:size]
      end
    end
  end
end
