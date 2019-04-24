# frozen_string_literal: true

module Gitlab
  class KeyedSessionStore
    delegate :[], :[]=, :clear, :nil?, to: :store

    def initialize(key)
      @key = key
    end

    def initiated?
      !SessionStore.current.nil?
    end

    def store
      return nil unless SessionStore.current

      SessionStore.current[@key] ||= {}
      SessionStore.current[@key]
    end
  end
end
