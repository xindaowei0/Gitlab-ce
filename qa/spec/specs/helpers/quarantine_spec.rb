# frozen_string_literal: true

require 'rspec/core/sandbox'

# From: https://github.com/rspec/rspec-core/blob/master/spec/support/sandboxing.rb
# Because testing RSpec with RSpec tries to modify the same global
# objects, we sandbox every test.
RSpec.configure do |c|
  c.around do |ex|
    RSpec::Core::Sandbox.sandboxed do |config|
      # If there is an example-within-an-example, we want to make sure the inner example
      # does not get a reference to the outer example (the real spec) if it calls
      # something like `pending`
      config.before(:context) { RSpec.current_example = nil }

      config.color_mode = :off

      orig_load_path = $LOAD_PATH.dup
      ex.run
      $LOAD_PATH.replace(orig_load_path)
    end
  end
end

# We use an example group wrapper to prevent the state of internal tests
# expanding into the global state
# See: https://github.com/rspec/rspec-core/issues/2603
def describe_successfully(*args, &describe_body)
  example_group    = RSpec.describe(*args, &describe_body)
  ran_successfully = example_group.run RaiseOnFailuresReporter
  expect(ran_successfully).to eq true
  example_group
end

# We don't care about most reporting, but we do want to know if a test fails
class RaiseOnFailuresReporter < RSpec::Core::NullReporter
  def self.example_failed(example)
    raise example.exception
  end
end

include QA::Specs::Helpers::Quarantine

describe QA::Specs::Helpers::Quarantine do
  describe '.skip_or_run_quarantined_tests' do
    it 'skips before hooks of quarantined tests' do
      executed_hooks = []

      RSpec.configure do |c|
        c.before(:context) do
          skip_or_run_quarantined_contexts(self.class.metadata, c.inclusion_filter.rules)
        end
      end

      group = RSpec.context 'quarantine', :quarantine do
        describe 'Quarantine with before hook' do
          before(:all) do
            executed_hooks << :before_all
          end
          example {}
        end
      end
      group.run

      expect(executed_hooks).to eq []
      expect(group.descendant_filtered_examples.first.execution_result.status).to eq(:pending)
    end
  end
end
