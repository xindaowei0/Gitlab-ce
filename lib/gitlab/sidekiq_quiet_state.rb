# frozen_string_literal: true

module Gitlab
  class SidekiqQuietState
    include Singleton

    def initialize
      @quiet = false
      @mutex = Mutex.new
    end

    # Thread-safe setter method
    def set_quiet(value)
      @mutex.synchronize do
        @quiet = value
      end
    end

    # Thread-safe getter method
    def quiet?
      @mutex.synchronize do
        @quiet
      end
    end
  end
end
