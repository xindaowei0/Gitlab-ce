# frozen_string_literal: true

module Import
  module PlaceholderReferences
    class << self
      def cache_key(import_source, import_uid)
        [:'placeholder-references', import_source, import_uid].join(':')
      end
    end
  end
end
