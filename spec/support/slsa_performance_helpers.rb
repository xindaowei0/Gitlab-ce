# frozen_string_literal: true

# Performance testing helpers for SLSA provenance features
module SlsaPerformanceHelpers
  # Benchmark a block of code and ensure it completes within time limit
  def benchmark_operation(description, max_time: 1.second)
    start_time = Time.current
    result = yield
    end_time = Time.current

    execution_time = end_time - start_time

    puts "⏱️  #{description}: #{execution_time.round(3)}s (limit: #{max_time}s)" if ENV['VERBOSE_PERFORMANCE']

    expect(execution_time).to be < max_time,
      "#{description} took #{execution_time.round(3)}s, expected < #{max_time}s"

    result
  end

  # Measure memory usage during operation
  def measure_memory_usage(description)
    GC.start # Start with clean slate
    initial_memory = ObjectSpace.count_objects

    result = yield

    GC.start # Clean up after operation
    final_memory = ObjectSpace.count_objects

    memory_diff = final_memory.merge(initial_memory) { |key, final, initial| final - initial }

    if ENV['VERBOSE_PERFORMANCE']
      puts "🧠 #{description} memory impact:"
      memory_diff.each { |type, count| puts "   #{type}: #{count}" if count > 0 }
    end

    result
  end

  # Count database queries during operation
  def count_queries(description, max_queries: 20)
    queries = []

    callback = ->(name, started, finished, unique_id, payload) do
      return unless payload[:sql]
      return if payload[:sql].include?('pg_') # Skip system queries
      return if payload[:sql].include?('information_schema') # Skip schema queries

      queries << {
        sql: payload[:sql],
        duration: finished - started
      }
    end

    ActiveSupport::Notifications.subscribed(callback, 'sql.active_record') do
      result = yield

      if ENV['VERBOSE_PERFORMANCE']
        puts "📊 #{description} - #{queries.count} queries:"
        queries.each_with_index do |query, i|
          puts "   #{i + 1}. #{query[:sql].truncate(100)} (#{query[:duration].round(4)}s)"
        end
      end

      expect(queries.count).to be <= max_queries,
        "#{description} executed #{queries.count} queries, expected <= #{max_queries}"

      return result
    end
  end

  # Test concurrent operations
  def test_concurrency(operation_count: 5, max_total_time: 10.seconds)
    start_time = Time.current

    threads = Array.new(operation_count) do |i|
      Thread.new do
        Thread.current.name = "worker-#{i}"
        yield(i)
      end
    end

    results = threads.map(&:value)
    end_time = Time.current

    total_time = end_time - start_time

    puts "🚀 Concurrent operations (#{operation_count} threads): #{total_time.round(3)}s" if ENV['VERBOSE_PERFORMANCE']

    expect(total_time).to be < max_total_time,
      "Concurrent operations took #{total_time.round(3)}s, expected < #{max_total_time}s"

    expect(results).to all(be_present)

    results
  end

  # Validate JSON output size and structure
  def validate_json_output(json_string, max_size: 100.kilobytes)
    json_size = json_string.bytesize

    expect(json_size).to be > 0, "JSON output should not be empty"
    expect(json_size).to be < max_size, "JSON output (#{json_size} bytes) exceeds limit (#{max_size} bytes)"

    # Validate it's parseable JSON
    parsed = JSON.parse(json_string)
    expect(parsed).to be_a(Hash)

    puts "📄 JSON output: #{json_size} bytes" if ENV['VERBOSE_PERFORMANCE']

    parsed
  end

  # Create builds with various artifact sizes for testing
  def create_build_with_artifact_size(size_category)
    runner_manager = create(:ci_runner_machine)
    pipeline = create(:ci_pipeline)

    case size_category
    when :small
      # Small artifact (~1KB)
      create(:ci_build, :artifacts, :finished, runner_manager: runner_manager, pipeline: pipeline)
    when :medium
      # Medium artifact simulation - would need custom factory
      build = create(:ci_build, :finished, runner_manager: runner_manager, pipeline: pipeline)
      # In real implementation, create larger artifacts here
      create(:ci_job_artifact, :archive, job: build, size: 1.megabyte)
      build
    when :large
      # Large artifact simulation - would need custom factory
      build = create(:ci_build, :finished, runner_manager: runner_manager, pipeline: pipeline)
      # In real implementation, create even larger artifacts here
      create(:ci_job_artifact, :archive, job: build, size: 100.megabytes)
      build
    else
      raise ArgumentError, "Unknown size category: #{size_category}"
    end
  end
end

RSpec.configure do |config|
  config.include SlsaPerformanceHelpers, :performance
end
