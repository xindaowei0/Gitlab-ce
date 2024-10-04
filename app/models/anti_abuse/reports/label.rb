# frozen_string_literal: true

module AntiAbuse
  module Reports
    class Label < ApplicationRecord
      self.table_name = 'abuse_report_labels'

      include CacheMarkdownField
      include Gitlab::SQL::Pattern

      cache_markdown_field :description

      DEFAULT_COLOR = ::Gitlab::Color.of('#6699cc')
      DESCRIPTION_LENGTH_MAX = 512.kilobytes

      attribute :color, ::Gitlab::Database::Type::Color.new, default: DEFAULT_COLOR

      has_many :label_links, foreign_key: :abuse_report_label_id, inverse_of: :abuse_report_label, class_name: 'AntiAbuse::Reports::LabelLink', dependent: :destroy # rubocop:disable Cop/ActiveRecordDependent -- reason
      has_many :abuse_reports, through: :label_links

      before_validation :strip_whitespace_from_title

      validates :color, color: true, presence: true

      # Don't allow ',' for label titles
      validates :title, presence: true, uniqueness: true, format: { with: /\A[^,]+\z/ }
      validates :title, length: { maximum: 255 }

      # we validate the description against DESCRIPTION_LENGTH_MAX only for labels being created and on updates if
      # the description changes to avoid breaking the existing labels which may have their descriptions longer
      validates :description, bytesize: { maximum: -> { DESCRIPTION_LENGTH_MAX } }, if: :validate_description_length?

      # Searches for labels with a matching title or description.
      #
      # This method uses ILIKE on PostgreSQL.
      #
      # query - The search query as a String.
      #
      # Returns an ActiveRecord::Relation.
      def self.search(query, **options)
        # make sure we prevent passing in disallowed columns
        search_in = case options[:search_in]
                    when [:title]
                      [:title]
                    when [:description]
                      [:description]
                    else
                      [:title, :description]
                    end

        fuzzy_search(query, search_in)
      end

      # Override Gitlab::SQL::Pattern.min_chars_for_partial_matching as
      # label queries are never global, and so will not use a trigram
      # index. That means we can have just one character in the LIKE.
      def self.min_chars_for_partial_matching
        1
      end

      def color
        super || DEFAULT_COLOR
      end

      def text_color
        color.contrast
      end

      def title=(value)
        if value.blank?
          super
        else
          write_attribute(:title, sanitize_value(value))
        end
      end

      def description=(value)
        if value.blank?
          super
        else
          write_attribute(:description, sanitize_value(value))
        end
      end

      private

      def validate_description_length?
        return false unless description_changed?

        previous_description = changes['description'].first
        # previous_description will be nil for new records
        return true if previous_description.blank?

        previous_description.bytesize <= DESCRIPTION_LENGTH_MAX || description.bytesize > previous_description.bytesize
      end

      def sanitize_value(value)
        CGI.unescapeHTML(Sanitize.clean(value.to_s))
      end

      def strip_whitespace_from_title
        self[:title] = title&.strip
      end
    end
  end
end
