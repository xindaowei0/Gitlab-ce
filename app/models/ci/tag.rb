# frozen_string_literal: true

module Ci
  class Tag < Ci::ApplicationRecord
    self.table_name = :tags

    has_many :taggings, dependent: :destroy, class_name: 'Ci::Tagging'

    validates :name, presence: true
    validates :name, uniqueness: { case_sensitive: true }
    validates :name, length: { maximum: 255 }

    def self.named(name)
      where(name: as_8bit_ascii(name))
    end

    def self.named_any(list)
      clause = list.map do |tag|
        sanitize_sql_for_named_any(tag).force_encoding('BINARY')
      end.join(' OR ')
      where(clause)
    end

    def self.named_like(name)
      clause = ["name ILIKE ? ESCAPE '!'",
        "%#{ActsAsTaggableOn::Utils.escape_like(name)}%"]
      where(clause)
    end

    def self.named_like_any(list)
      clause = list.map do |tag|
        sanitize_sql(["name ILIKE ? ESCAPE '!'",
          "%#{ActsAsTaggableOn::Utils.escape_like(tag.to_s)}%"])
      end.join(' OR ')
      where(clause)
    end

    def self.for_context(context)
      joins(:taggings)
        .where(taggings: { context: context })
        .select("DISTINCT tags.*")
    end

    ### CLASS METHODS:

    def self.find_or_create_with_like_by_name(name)
      find_or_create_all_with_like_by_name([name]).first
    end

    def find_or_create_all_with_like_by_name(*list)
      list = Array(list).flatten

      return [] if list.empty?

      existing_tags = named_any(list)

      missing = list.reject do |tag_name|
        existing_tags.find { |tag| tag.name == tag_name }
      end

      if missing.empty?
        new_tags = []
      else
        attributes_to_add = missing.map do |tag_name|
          { name: tag_name }
        end

        insert_all(attributes_to_add, unique_by: :name)
        new_tags = named_any(missing)
      end

      existing_tags + new_tags
    end

    ### INSTANCE METHODS:

    def ==(other)
      super || (other.is_a?(Tag) && name == other.name)
    end

    def to_s
      name
    end

    class << self
      private

      def as_8bit_ascii(string)
        string.to_s.mb_chars
      end

      def sanitize_sql_for_named_any(tag)
        sanitize_sql(["name = ?", as_8bit_ascii(tag)])
      end
    end
  end
end
