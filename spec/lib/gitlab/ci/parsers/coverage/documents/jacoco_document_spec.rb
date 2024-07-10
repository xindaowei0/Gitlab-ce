# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Ci::Parsers::Coverage::Documents::JacocoDocument,
  feature_category: :code_testing do
  subject(:parse_report) do
    Nokogiri::XML::SAX::Parser.new(described_class.new(coverage_report, project_path, paths)).parse(xml)
  end

  describe '#parse!' do
    let(:coverage_report) { Gitlab::Ci::Reports::CoverageReport.new }
    let(:project_path) { 'foo/bar' }
    let(:windows_path) { 'foo\bar' }
    let(:paths) { ['org/acme/AnotherResource.java'] }
    let(:xml) { fixture_file_upload(Rails.root.join('spec/fixtures/jacoco/coverage.xml'), 'text/xml') }

    it 'parses the file' do
      parse_report
    end
  end
end
