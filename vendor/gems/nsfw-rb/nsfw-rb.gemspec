# frozen_string_literal: true

require_relative "lib/nsfw/version"

Gem::Specification.new do |spec|
  spec.name          = "nsfw-rb"
  spec.version       = NSFW::VERSION
  spec.authors       = ["Miles Zimmerman", "GitLab"]
  spec.email         = ["miles@zim.dev"]

  spec.summary       = "Detect NSFW images quickly using a pre-trained model ported from nsfwjs"
  spec.description   = "Detect NSFW images quickly using a pre-trained ONNX model. " \
                       "Fork of github.com/mileszim/nsfw-rb with onnxruntime compatibility fixes."
  spec.homepage      = "https://gitlab.com/gitlab-org/gitlab/-/tree/master/vendor/gems/nsfw-rb"
  spec.license       = "MIT"
  spec.required_ruby_version = Gem::Requirement.new(">= 3.0.0")

  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = "https://github.com/mileszim/nsfw-rb"

  spec.files = Dir.chdir(File.expand_path(__dir__)) do
    Dir.glob("{lib,vendor}/**/*") + %w[LICENSE.txt README.md]
  end
  spec.require_paths = ["lib"]

  spec.add_dependency "mini_magick", ">= 4.11"
  spec.add_dependency "onnxruntime", ">= 0.9"
end
