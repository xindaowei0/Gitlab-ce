# frozen_string_literal: true

require 'benchmark'

CONFIG = {
  spec: {
    inputs: {
      test_array: {
        type: 'array'
      },
      test_empty: nil,
      test_boolean: {
        type: 'boolean',
        default: false
      },
      test_regex: {
        regex: '^asdf'
      }
    }
  }
}.freeze

SCHEMA_DIR = Rails.root.join('lib/gitlab/ci/config/schemas')
SCHEMA = JSONSchemer.schema(Pathname.new(SCHEMA_DIR).join('header.json'))

Gitlab::Ci::Config::Header::Root.new(CONFIG).tap do |header|
  header.key = 'header'

  header.compose!
end

Gitlab::Ci::Config::JsonHeader.new(CONFIG, SCHEMA)

def benchmark_ruby(runs)
  Benchmark.bm do |benchmark|
    benchmark.report("CI Header Ruby validation - #{runs} runs") do
      Gitlab::SafeRequestStore.ensure_request_store do
        runs.times do
          Gitlab::Ci::Config::Header::Root.new(CONFIG).tap do |header|
            header.key = 'header'

            header.compose!
          end
        end
      end
    end
  end
end

def benchmark_json(runs)
  Benchmark.bm do |benchmark|
    benchmark.report("CI Header JSON Schema validation - #{runs} runs") do
      runs.times do
        Gitlab::SafeRequestStore.ensure_request_store do
          Gitlab::Ci::Config::JsonHeader.new(CONFIG, SCHEMA)
        end
      end
    end
  end
end

benchmark_ruby(1)
benchmark_json(1)

benchmark_ruby(5)
benchmark_json(5)

benchmark_ruby(50)
benchmark_json(50)

benchmark_ruby(500)
benchmark_json(500)
