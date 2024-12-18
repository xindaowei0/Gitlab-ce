# frozen_string_literal: true

module BlackBox
  Error = Class.new(StandardError)

  def self.fetch
    @@fetch_count ||= 0
    @@fetch_count += 1

    n = rand(5)
    raise(Error, "Something went wrong") if (@@fetch_count % 4) == 0

    sleep(n)
    n
  end
end
