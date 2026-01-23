# frozen_string_literal: true

# This file patches cops from gitlab-styles gem to be more permissive.
# It must be loaded AFTER all other cop files.

module GitLabCopPatches
  module CodeReuseActiveRecordPatch
    # GitLab-specific NOT_ALLOWED list with common methods removed
    GITLAB_NOT_ALLOWED = {
      average: true,
      calculate: true,
      count_by_sql: true,
      create_with: true,
      distinct: false,
      eager_load: true,
      exists?: true,
      find_by: true,
      find_by!: true,
      find_by_sql: true,
      find_each: true,
      find_in_batches: true,
      find_or_create_by: true,
      find_or_create_by!: true,
      find_or_initialize_by: true,
      first!: false,
      first_or_create: true,
      first_or_create!: true,
      first_or_initialize: true,
      from: true,
      group: true,
      having: true,
      ids: false,
      includes: true,
      joins: true,
      lock: false,
      many?: false,
      offset: true,
      order: true,
      # pluck: true,  # REMOVED - allowed in services/finders, but not serializers/presenters
      preload: true,
      readonly: false,
      references: true,
      reorder: true,
      rewhere: true,
      take: false,
      take!: false,
      unscope: false,
      # where: false,  # REMOVED - allowed in services/finders, but not serializers/presenters
      with: true
    }.freeze

    # Methods that should be forbidden in serializers/presenters
    # Per @tkuah: serializers/presenters should not build or issue queries
    FORBIDDEN_IN_SERIALIZERS = %i[where pluck].freeze

    def on_send(node)
      receiver = node.children[0]
      send_name = node.children[1]
      first_arg = node.children[2]

      return unless receiver

      # Check if method is in the general NOT_ALLOWED list
      if GITLAB_NOT_ALLOWED.key?(send_name)
        return if GITLAB_NOT_ALLOWED[send_name] && !first_arg

        add_offense(node.loc.selector)
      # Check if method is forbidden in serializers/presenters
      elsif FORBIDDEN_IN_SERIALIZERS.include?(send_name) && in_serializer_or_presenter?
        add_offense(node.loc.selector, message: "#{send_name} should not be used in serializers or presenters")
      end
    end

    private

    def in_serializer_or_presenter?
      file_path = processed_source.file_path
      file_path.include?('/serializers/') ||
        file_path.include?('/presenters/') ||
        file_path.end_with?('_serializer.rb') ||
        file_path.end_with?('_presenter.rb')
    end
  end
end

# Patch the CodeReuse/ActiveRecord cop
Rubocop::Cop::CodeReuse::ActiveRecord.prepend(GitLabCopPatches::CodeReuseActiveRecordPatch)
