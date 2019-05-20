require 'objspace'

module Gitlab
  class DeepSize
    DEFAULT_MAX_SIZE = 1.megabyte
    DEFAULT_MAX_DEPTH = 100

    def initialize(root, max_size: DEFAULT_MAX_SIZE, max_depth: DEFAULT_MAX_DEPTH)
      @root = root
      @max_size = max_size
      @max_depth = max_depth
      @size = 0
      @depth = 0

      calculate!
    end

    def valid?
      !too_big? && !too_deep?
    end

    private

    def calculate!
      add_object(@root)
    end

    def too_big?
      @size > @max_size
    end

    def too_deep?
      @depth > @max_depth
    end

    def add_object(object)
      @size += ObjectSpace.memsize_of(object)
      return unless valid?

      add_array(object) if object.is_a?(Array)
      add_hash(object) if object.is_a?(Hash)
    end

    def add_array(object)
      @depth += 1
      object.each do |n| 
        add_object(n)
        return unless valid?
      end
      @depth -= 1
    end

    def add_hash(object)
      @depth += 1
      object.each do |key, value|
        add_object(key)
        add_object(value)
        return unless valid?
      end
      @depth -= 1
    end
  end
end
