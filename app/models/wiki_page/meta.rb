# frozen_string_literal: true

class WikiPage
  class Meta < ApplicationRecord
    include HasWikiPageMetaAttributes

    self.table_name = 'wiki_page_meta'

    belongs_to :project, optional: true
    belongs_to :namespace, optional: true

    has_many :slugs, class_name: 'WikiPage::Slug', foreign_key: 'wiki_page_meta_id', inverse_of: :wiki_page_meta

    validate :project_or_namespace_present?

    alias_method :resource_parent, :project

    def container_key
      namespace.present? ? :namespace_id : :project_id
    end

    private

    def project_or_namespace_present?
      return if project.present? || namespace.present?

      errors.add(:base,
        'WikiPage::Meta should belong to either project or namespace.')
    end
  end
end
