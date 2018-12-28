require_relative '../qa'

Dir[::File.join(__dir__, 'support', '**', '*.rb')].each { |f| require f }

RSpec.configure do |config|
  config.before do |example|
    QA::Runtime::Logger.debug("Starting test: #{example.full_description}") if QA::Runtime::Env.debug?

    # If quarantine is focussed, skip test unless metadata includes all inclusion filters
    # This lets us run only quarantined tests in a particular category. E.g., we
    # run just the quarantined smoke tests
    if config.inclusion_filter[:quarantine]
      skip('Running only focussed tests in quarantine') unless metadata_includes_all_inclusion_filter_rules?(example, config)
    end
  end

  config.before(:each, :quarantine) do |example|
    # Skip tests in quarantine unless we explicitly focus on them
    # We could use an exclusion filter, but this way the test report will list
    # the quarantined tests when they're not run so that we're aware of them
    skip('In quarantine') unless config.inclusion_filter[:quarantine]
  end

  config.expect_with :rspec do |expectations|
    expectations.include_chain_clauses_in_custom_matcher_descriptions = true
  end

  config.mock_with :rspec do |mocks|
    mocks.verify_partial_doubles = true
  end

  config.shared_context_metadata_behavior = :apply_to_host_groups
  config.disable_monkey_patching!
  config.expose_dsl_globally = true
  config.profile_examples = 10
  config.order = :random
  Kernel.srand config.seed
end

def metadata_includes_all_inclusion_filter_rules?(example, config)
  config.inclusion_filter.rules.keys.all? { |key| example.metadata.keys.include? key }
end
