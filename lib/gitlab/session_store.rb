# frozen_string_literal: true

module Gitlab
  class SessionStore
    STORE_KEY = :session_storage

    class << self
      def with_session(session)
        old = self.current
        self.current = session
        yield
      ensure
        self.current = old
      end

      def current
        store[STORE_KEY]
      end

      protected

      def current=(value)
        store[STORE_KEY] = value
      end

      def store
        Thread.current
      end
    end
  end
end
