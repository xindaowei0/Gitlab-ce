# frozen_string_literal: true

module Import
  module WaitsForPlaceholderReferences
    extend ActiveSupport::Concern
    include Gitlab::ClassAttributes

    def pending_references?
      pending_references_count > 0
    end

    private

    def pending_references_count
      Gitlab::Cache::Import::Caching.set_count(pending_references_cache_key)
    end

    def pending_references_cache_key
      uid = instance_exec(&self.class.get_import_uid)

      Import::PlaceholderReferences.cache_key(self.class.get_import_source, uid)
    end

    class_methods do
      def import_source(source)
        set_class_attribute(:import_source, source)
      end

      def import_uid(uid)
        set_class_attribute(:import_uid, uid)
      end

      def get_import_source
        get_class_attribute(:import_source)
      end

      def get_import_uid
        get_class_attribute(:import_uid)
      end
    end
  end
end
