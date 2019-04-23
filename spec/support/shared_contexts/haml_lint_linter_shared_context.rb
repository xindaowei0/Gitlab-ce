# frozen_string_literal: true

module IndentNormalizer
  # Strips off excess leading indentation from each line so we can use Heredocs
  # for writing code without having the leading indentation count.
  def normalize_indent(code)
    leading_indent = code[/^(\s*)/, 1]
    code.lstrip.gsub(/\n#{leading_indent}/, "\n")
  end
end

RSpec.configure do |_config|
  include IndentNormalizer
end

# Makes writing tests for linters a lot DRYer by taking any currently `haml`
# variable defined via `let` and normalizing it and running the linter against
# it, allowing specs to simply specify whether a lint was reported.
shared_context 'haml_lint linter' do
  let(:options) do
    { config: HamlLint::ConfigurationLoader.default_configuration }
  end

  let(:config) { options[:config].for_linter(described_class) }

  let(:document) { HamlLint::Document.new(normalize_indent(haml), options) }

  subject { described_class.new(config) }

  before do
    subject.run(document)
  end
end
