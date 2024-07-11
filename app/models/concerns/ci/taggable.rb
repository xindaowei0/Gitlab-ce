# frozen_string_literal: true

module Ci
  module Taggable
    class TagListType < ActiveModel::Type::Value
    end

    extend ActiveSupport::Concern

    included do
      after_save :save_tags

      has_many :tag_taggings, -> { includes(:tag).where(context: :tags) },
        as: :taggable,
        class_name: 'Ci::Tagging',
        dependent: :destroy,
        after_add: :dirtify_tag_list,
        after_remove: :dirtify_tag_list

      has_many :tags,
        class_name: 'Ci::Tag',
        through: :tag_taggings,
        source: :tag

      has_many :taggings, as: :taggable, dependent: :destroy, class_name: '::Ci::Tagging'
      has_many :base_tags, through: :taggings, source: :tag, class_name: '::Ci::Tag'

      attribute :tag_list, TagListType.new
    end

    def tag_list
      variable_name = "@tag_list"
      instance_variable_get(variable_name) || instance_variable_set(variable_name,
        TagList.new(tags_on(:tags).map(&:name)))
    end

    def tag_list=(new_tags)
      parsed_new_list = Parser.new(new_tags).parse

      if parsed_new_list.sort != tag_list.sort
        unless tag_list_changed?
          @attributes["tag_list"] = ActiveModel::Attribute.from_user("tag_list", tag_list, TagListType.new)
        end

        write_attribute("tag_list", parsed_new_list)
      end

      instance_variable_set(:@tag_list, parsed_new_list)
    end

    def dirtify_tag_list(_tagging)
      attribute_will_change! "tag_list"
    end

    def taggable_on(preserve_tag_order, *tag_types)
      super(preserve_tag_order, *tag_types)
    end

    # all column names are necessary for PostgreSQL group clause
    def grouped_column_names_for(object)
      object.column_names.map { |column| "#{object.table_name}.#{column}" }.join(', ')
    end

    def tagged_with(tags, options = {})
      tag_list = Parser.new(tags).parse
      options = options.dup

      return none if tag_list.empty?

      ::ActsAsTaggableOn::Taggable::TaggedWithQuery.build(self,
        ActsAsTaggableOn::Tag, ActsAsTaggableOn::Tagging,
        tag_list, options)
    end

    ##
    # Returns all tags that are not owned of a given context
    def tags_on(context)
      base_tags.where(["taggings.context = ? AND taggings.tagger_id IS NULL", context.to_s])
    end

    def tag_list_cache_set_on(context)
      variable_name = "@#{context.to_s.singularize}_list"
      instance_variable_defined?(variable_name) && instance_variable_get(variable_name)
    end

    def save_tags
      return unless tag_list_cache_set_on(:tags)

      # List of currently assigned tag names
      tag_list = tag_list_cache_on(:tags).uniq

      # Find existing tags or create non-existing tags:
      tags = find_or_create_tags_from_list_with_context(tag_list, :tags)

      # Tag objects for currently assigned tags
      current_tags = tags_on(:tags)

      # Tag maintenance based on whether preserving the created order of tags
      old_tags = current_tags - tags
      new_tags = tags - current_tags

      # Destroy old taggings:
      taggings.not_owned.by_context(:tags).where(tag_id: old_tags).destroy_all if old_tags.present?

      # Create new taggings:
      new_tags.each do |tag|
        taggings.create!(tag_id: tag.id, context: 'tags', taggable: self)
      end

      true
    end
  end
end
