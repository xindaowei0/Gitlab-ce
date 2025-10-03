# frozen_string_literal: true

require 'benchmark'

seed_timer = Module.new do
  def run
    duration = Benchmark.realtime { super }

    printf "== Seeding took %.2f seconds\n", duration
  end

  private

  def run_file(filename)
    duration = Benchmark.realtime { super }

    printf "== %s took %.2f seconds\n", filename, duration
  end
end

SeedFu::Runner.prepend seed_timer

# Required for `Gitlab::Seeder.parallel_each` which only used for seeding
# development fixtures.
if Rails.env.development? || Rails.env.test?
  grpc_fork_support = Module.new do
    def seed(...)
      ENV['GRPC_ENABLE_FORK_SUPPORT'] = '1'

      super
    end
  end

  SeedFu.singleton_class.prepend grpc_fork_support
end
