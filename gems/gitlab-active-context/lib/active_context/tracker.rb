# frozen_string_literal: true

module ActiveContext
  class Tracker
    def self.track!(*objects)
      return 0 if objects.empty?

      objects_by_queue = objects.group_by { |obj| obj.class.queue }

      objects_by_queue.each do |q, objs|
        refs = objs.flat_map(&:references)

        q.push(refs)
      end

      objects.count
    end
  end
end
