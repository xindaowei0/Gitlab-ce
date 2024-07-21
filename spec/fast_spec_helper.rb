# frozen_string_literal: true

if $LOADED_FEATURES.include?(File.expand_path('spec_helper.rb', __dir__))
  # There's no need to load anything here if spec_helper is already loaded
  # because spec_helper is more extensive than fast_spec_helper
  return
end

require_relative '../config/bundler_setup'

def app_requires_and_configuration
  require_relative 'deprecation_warnings'
  require 'active_support/all'
  require 'pry'
  require 'gitlab/utils/all'
  require_relative 'rails_autoload'
  ENV['IN_MEMORY_APPLICATION_SETTINGS'] = 'true'
  require_relative '../config/settings'
  require_relative '../lib/gitlab'
end

def spec_requires_and_configuration
  # Enable zero monkey patching mode before loading any other RSpec code.
  RSpec.configure(&:disable_monkey_patching!)

  require 'rspec-parameterized'
  require 'gitlab/rspec/next_instance_of'
  require_relative 'support/rspec'
  require_relative 'support/matchers/result_matchers'
  require_relative 'support/railway_oriented_programming'
  require_relative 'simplecov_env'

  RSpec.configure do |config|
    config.include NextInstanceOf
    config.mock_with :rspec do |mocks|
      mocks.verify_doubled_constant_names = false
    end
  end
end

def domain_specific_requires_and_configuration
  # If you want to extensively use `fast_spec_helper` for your domain or
  # bounded context (https://handbook.gitlab.com/handbook/engineering/architecture/design-documents/modular_monolith/bounded_contexts/),
  # but don't want to have to repeat the same require statement or configuration across multiple spec files, you can
  # add a custom fast_spec_helper for your domain and require it here.
  # Just make sure your additions don't do anything to noticably increase the runtime of `fast_spec_helper`!

  # Remote Development domain
  require_relative('../ee/spec/support/fast_spec/remote_development/fast_spec_helper_support') if Gitlab.ee?

  # Web IDE domain
  require_relative 'support/fast_spec/web_ide/fast_spec_helper_support'
end

def post_require_configuration
  # NOTE: Consider making any common RSpec configuration tweaks in `spec/support/rspec.rb` instead of here,
  # because it is also used by `spec/spec_helper.rb`.

  SimpleCovEnv.start!
  ActiveSupport::XmlMini.backend = 'Nokogiri'
end

app_requires_and_configuration
spec_requires_and_configuration
domain_specific_requires_and_configuration
post_require_configuration

require_relative('../jh/spec/fast_spec_helper') if Gitlab.jh?
