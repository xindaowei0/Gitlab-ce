# frozen_string_literal: true

require_relative 'lib/cyclonedx_proto/version'

Gem::Specification.new do |spec|
  spec.name = "cyclonedx-proto"
  spec.version = CyclonedxProto.version
  spec.authors = ["group::security insights"]
  spec.email = ["engineering@gitlab.com"]

  spec.description = spec.summary = "CycloneDX data structures generated from protobuf definitions"
  spec.homepage = "https://gitlab.com/gitlab-org/gitlab/-/tree/master/gems/cyclonedx-proto"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.0"
  spec.metadata["rubygems_mfa_required"] = "true"

  spec.files = Dir['lib/**/*.rb']
  spec.require_paths = ["lib"]

  spec.add_development_dependency 'gitlab-styles'
end
