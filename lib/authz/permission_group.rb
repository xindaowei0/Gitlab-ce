# frozen_string_literal: true

module Authz
  class PermissionGroup
    include Authz::Concerns::YamlLoadable

    class << self
      private

      def config_path
        Rails.root.join("config/authz/permission_groups/**/*.yml")
      end
    end

    attr_reader :definition

    def initialize(definition, source_file)
      @definition = definition
      @source_file = source_file
    end

    def permissions
      definition[:permissions].map(&:to_sym).sort.uniq
    end

    def name
      definition[:name]
    end

    def description
      definition[:description]
    end

    def available_for_tokens?
      definition[:available_for_tokens] || false
    end
  end
end
