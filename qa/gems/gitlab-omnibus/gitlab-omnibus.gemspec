# frozen_string_literal: true

require_relative "lib/gitlab/omnibus/version"

Gem::Specification.new do |spec|
  spec.name = "gitlab-omnibus"
  spec.license = "MIT"
  spec.version = Gitlab::Omnibus::VERSION

  spec.authors = ["GitLab Quality"]
  spec.email = ["quality@gitlab.com"]

  spec.summary = "Omnibus deployment orchestrator"
  spec.description = "CLI tool to setup and configure the environment for Omnibus builds"
  spec.required_ruby_version = Gem::Requirement.new(">= 3.0")

  spec.files = Dir["README.md", "LICENSE.txt", "lib/**/*", "exe/omnibus"]
  spec.bindir = "exe"
  spec.executables = "omnibus"
  spec.require_paths = ["lib"]

  spec.add_dependency "activesupport", ">= 7"
  spec.add_dependency "rainbow", "~> 3.1"
  spec.add_dependency "require_all", "~> 3.0"
  spec.add_dependency "thor", "~> 1.3"
  spec.add_dependency "tty-prompt", "~> 0.23.1"
  spec.add_dependency "tty-spinner", "~> 0.9.3"
  spec.add_dependency "tty-which", "~> 0.5.0"
end
