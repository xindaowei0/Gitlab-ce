# frozen_string_literal: true

require 'stackprof'

module StackprofPerSpec

  def self.install!
    # Work around rspec fail-fast running this file because it thinks it's a spec, even though spec_helper includes it.
    if defined?($stackprof_per_spec_installed) && $stackprof_per_spec_installed
      puts 'Duplicate install detected! Was StackprofPerSpec file included twice?'
      return
    end
    $stackprof_per_spec_installed = true


    RSpec.configure do |config|
      config.before(:all, :stackprof) do
        StackprofPerSpec.start
      end

      config.after(:all, :stackprof) do |example|
        StackprofPerSpec.finish(example)
      end
    end
  end

  def self.start
    puts 'starting stackprof'
    raise "Cannot nest stackprof calls!" if StackProf.running?
    StackProf.start(
      mode: :wall,
      interval: 10100, # in us, 99hz
      raw: true # Needed for flamegraphs
    )
  end

  def self.finish(example)
    raise "Stackprof was not running!" unless StackProf.running?
    StackProf.stop
    puts 'finishing stackprof'
    location = example.class.metadata[:location]
    # Turn a file path like ./spec/path/to/spec.rb:123 into spec_path_to_spec_123
    # Bug: this ends up prefixing a `_` so the resulting file gets 2
    location_sanitized = location.gsub(/\.?\//, '_').gsub('.rb', '').gsub(':', '_')

    base_path = if ENV['CI']
                  'rspec'
                else
                  'tmp'
                end
    out_filename = "#{base_path}/stackprof_#{location_sanitized}.json.gz"

    Zlib::GzipWriter.open(out_filename) do |gz|
      gz.puts Gitlab::Json.generate(StackProf.results)
    end
    puts "Wrote stackprof dump to #{out_filename}"
  end
end

StackprofPerSpec.install!
