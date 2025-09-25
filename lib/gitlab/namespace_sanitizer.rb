# frozen_string_literal: true

module Gitlab
  class NamespaceSanitizer
    def self.sanitize(namespace)
      namespace.downcase.gsub(/[^-a-z0-9]/, '-').gsub(/^-+/, '').chomp('-').first(63)
    end
  end
end
