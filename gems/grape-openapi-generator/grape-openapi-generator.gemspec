Gem::Specification.new do |spec|
  spec.name          = "grape-openapi-generator"
  spec.version       = "0.1.0"
  spec.authors       = ["Your Name"]
  spec.email         = ["your.email@example.com"]
  spec.summary       = "Generate OpenAPI 3.0 specifications from Grape APIs"
  spec.description   = "A Ruby gem that introspects Grape API definitions and generates OpenAPI 3.0 specification files"
  spec.homepage      = "https://github.com/yourusername/grape-openapi-generator"
  spec.license       = "MIT"
  spec.required_ruby_version = ">= 2.6.0"

  spec.files         = Dir["lib/**/*", "README.md", "LICENSE"]
  spec.require_paths = ["lib"]

  spec.add_runtime_dependency "grape", ">= 1.0"
  spec.add_runtime_dependency "activesupport", ">= 5.0"

  spec.add_development_dependency "rspec", "~> 3.0"
  spec.add_development_dependency "rake", "~> 13.0"
  spec.add_development_dependency "grape-entity"
end
