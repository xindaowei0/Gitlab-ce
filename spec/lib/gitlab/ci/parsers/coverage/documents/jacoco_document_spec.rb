# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Ci::Parsers::Coverage::Documents::JacocoDocument,
  feature_category: :code_testing do
  subject(:parse_report) do
    Nokogiri::XML::SAX::Parser.new(described_class.new(coverage_report,
      modified_files)).parse(xml)
  end

  describe '#parse!' do
    let(:coverage_report) { Gitlab::Ci::Reports::CoverageReport.new }
    let(:modified_files) { %w[src/main/org/acme/AnotherResource.java src/main/org/acme/ExampleResource.java] }
    let(:project_path) { 'root/someproject' }
    let(:xml) { fixture_file_upload(Rails.root.join('spec/fixtures/jacoco/coverage.xml'), 'text/xml') }

    it 'parses the file' do
      parse_report

      expect(coverage_report.files).to match({
        "src/main/org/acme/AnotherResource.java" => { 9 => 0, 14 => 0 },
        "src/main/org/acme/ExampleResource.java" => { 9 => 3, 14 => 2 }
      })
    end

    # context 'when the report format is invalid' do
    #   context 'when an invalid tag is provided' do
    #   end
    #
    #   context 'when the xml syntax is invalid' do
    #   end
    # end
    #
    # context 'when the file path is windows formatted' do
    #   it 'converts the paths to unix' do
    #   end
    # end
  end
end
