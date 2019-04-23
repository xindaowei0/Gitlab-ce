require 'spec_helper'
require 'haml_lint'

describe HamlLint::Linter::NoPlainNodes do
  include_context 'haml_lint linter'

  context 'reports when a tag has an inline plain node' do
    let(:haml) { '%tag Hello Tanuki' }

    it { is_expected.to report_lint }
  end

  context 'reports when a tag has multiline plain nodes' do
    let(:haml) { <<-HAML }
      %tag
        Hello
        Tanuki
    HAML

    it { is_expected.to report_lint }
  end

  context 'reports when a tag has an inline plain node with interpolation' do
    let(:haml) { '%tag Hello #{"Tanuki"}!' } # rubocop:disable Lint/InterpolationCheck

    it { is_expected.to report_lint }
  end

  context 'does not report when a tag has an inline script' do
    let(:haml) { '%tag= "Hello Tanuki"' }

    it { is_expected.not_to report_lint }
  end

  context 'does not report when a tag is empty' do
    let(:haml) { '%tag' }

    it { is_expected.not_to report_lint }
  end
end
