# frozen_string_literal: true

module Gitlab
  module ImportExport
    class Reader
      attr_reader :tree, :attributes_finder

      def initialize(shared:)
        @shared = shared
        config_hash = ImportExport::Config.new.to_h.deep_symbolize_keys
        @attributes_finder = Gitlab::ImportExport::AttributesFinder.new(
          tree: config_hash[:tree],
          included_attributes: config_hash[:included_attributes],
          excluded_attributes: config_hash[:excluded_attributes],
          methods: config_hash[:methods],
          preloads: config_hash[:preloads])
      end

      # Outputs a hash in the format described here: http://api.rubyonrails.org/classes/ActiveModel/Serializers/JSON.html
      # for outputting a project in JSON format, including its relations and sub relations.
      def project_tree
        attributes_finder.find(:project)
      rescue => e
        @shared.error(e)
        false
      end

      def group_members_tree
        attributes_finder.find(:project_members)
      end
    end
  end
end
