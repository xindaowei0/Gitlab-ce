# frozen_string_literal: true

# rubocop:disable Gitlab/NamespacedClass -- Base method live in the global namespace
module Gitlab
  class XmlConverter < ActiveSupport::XMLConverter
    # Override the default Nokogiri parser in to allow parsing huge XML files
    def initialize(xml, disallowed_types = nil)
      doc = Nokogiri::XML(xml, &:huge)
      raise doc.errors.first unless doc.errors.empty?

      # These two variables are internally required by `ActiveSupport::XMLConverter`
      @xml = normalize_keys(doc.to_hash)
      @disallowed_types = disallowed_types || DISALLOWED_TYPES
    end
  end
end
# rubocop:enable Gitlab/NamespacedClass
