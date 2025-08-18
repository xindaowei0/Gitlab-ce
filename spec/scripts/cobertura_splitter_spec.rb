# frozen_string_literal: true

require 'fast_spec_helper'
require 'tempfile'
require 'nokogiri'

# Load the class from the script
require_relative '../../scripts/cobertura_splitter'

RSpec.describe CoberturaSplitter, feature_category: :tooling do
  let(:sample_coverage_xml) do
    <<~XML
      <?xml version='1.0'?>
      <!DOCTYPE coverage SYSTEM "http://cobertura.sourceforge.net/xml/coverage-04.dtd">
      <coverage line-rate="0.98" lines-covered="1000" lines-valid="1020" complexity="0" version="0" timestamp="1755522175">
        <sources>
          <source>/builds/gitlab-org/gitlab</source>
        </sources>
        <packages>
          <package name="Controllers" line-rate="0.98" complexity="0">
            <classes>
              <class name="ApplicationController" filename="app/controllers/application_controller.rb" line-rate="1.0" complexity="0">
                <methods/>
                <lines>
                  <line number="1" hits="100"/>
                  <line number="2" hits="200"/>
                </lines>
              </class>
            </classes>
          </package>
          <package name="Models" line-rate="0.95" complexity="0">
            <classes>
              <class name="User" filename="app/models/user.rb" line-rate="0.95" complexity="0">
                <methods/>
                <lines>
                  <line number="1" hits="50"/>
                  <line number="2" hits="0"/>
                </lines>
              </class>
            </classes>
          </package>
          <package name="Helpers" line-rate="1.0" complexity="0">
            <classes>
              <class name="ApplicationHelper" filename="app/helpers/application_helper.rb" line-rate="1.0" complexity="0">
                <methods/>
                <lines>
                  <line number="1" hits="25"/>
                </lines>
              </class>
            </classes>
          </package>
        </packages>
      </coverage>
    XML
  end

  let(:temp_file) do
    file = Tempfile.new(['coverage', '.xml'])
    file.write(sample_coverage_xml)
    file.close
    file
  end

  let(:temp_dir) { File.dirname(temp_file.path) }

  subject(:splitter) { described_class.new(temp_file.path) }

  after do
    # Clean up any created split files
    Dir.glob("#{temp_dir}/coverage-*.xml").each { |f| File.delete(f) } if temp_dir
    temp_file.unlink if temp_file
  end

  describe '#initialize' do
    it 'loads the XML file' do
      expect(splitter.instance_variable_get(:@input_file)).to eq(temp_file.path)
      expect(splitter.instance_variable_get(:@doc)).to be_a(Nokogiri::XML::Document)
    end

    context 'when file does not exist' do
      it 'raises an error' do
        expect { described_class.new('nonexistent.xml') }.to raise_error(Errno::ENOENT)
      end
    end
  end

  describe '#split' do
    context 'with default packages_per_file' do
      it 'creates one file when packages fit in default chunk size' do
        result = splitter.split

        expect(result.size).to eq(1)
        expect(result.first[:package_count]).to eq(3)
      end

      it 'creates output files with correct naming' do
        result = splitter.split

        output_file = result.first[:path]
        expect(File.basename(output_file)).to eq('coverage-0.xml')
        expect(File.exist?(output_file)).to be true
      end

      it 'returns file information' do
        result = splitter.split

        file_info = result.first
        expect(file_info).to have_key(:path)
        expect(file_info).to have_key(:size_mb)
        expect(file_info).to have_key(:package_count)
        expect(file_info[:size_mb]).to be >= 0.0 # Small files might be 0.0MB when rounded
      end
    end

    context 'with custom packages_per_file' do
      it 'splits into multiple files based on package count' do
        result = splitter.split(packages_per_file: 2)

        expect(result.size).to eq(2)
        expect(result[0][:package_count]).to eq(2)
        expect(result[1][:package_count]).to eq(1)
      end

      it 'creates correctly named files' do
        result = splitter.split(packages_per_file: 2)

        expect(File.basename(result[0][:path])).to eq('coverage-0.xml')
        expect(File.basename(result[1][:path])).to eq('coverage-1.xml')
      end
    end

    context 'with packages_per_file of 1' do
      it 'creates one file per package' do
        result = splitter.split(packages_per_file: 1)

        expect(result.size).to eq(3)
        result.each do |file_info|
          expect(file_info[:package_count]).to eq(1)
        end
      end
    end

    describe 'generated XML structure' do
      it 'creates valid XML files' do
        result = splitter.split(packages_per_file: 2)

        result.each do |file_info|
          xml_content = File.read(file_info[:path])

          expect(xml_content).to include('<?xml version="1.0" encoding="UTF-8"?>')
          expect(xml_content).to include('<!DOCTYPE coverage SYSTEM')
          expect(xml_content).to include('<coverage')
          expect(xml_content).to include('</coverage>')

          # Validate it's parseable
          doc = Nokogiri::XML(xml_content)
          expect(doc.errors).to be_empty
        end
      end

      it 'preserves coverage attributes' do
        result = splitter.split

        xml_content = File.read(result.first[:path])
        doc = Nokogiri::XML(xml_content)
        coverage_node = doc.at_xpath('//coverage')

        expect(coverage_node['line-rate']).to eq('0.98')
        expect(coverage_node['lines-covered']).to eq('1000')
        expect(coverage_node['timestamp']).to eq('1755522175')
      end

      it 'preserves sources section' do
        result = splitter.split

        xml_content = File.read(result.first[:path])
        doc = Nokogiri::XML(xml_content)
        source_nodes = doc.xpath('//source')

        expect(source_nodes.size).to eq(1)
        expect(source_nodes.first.text).to eq('/builds/gitlab-org/gitlab')
      end

      it 'includes correct packages in each file' do
        result = splitter.split(packages_per_file: 2)

        first_file_doc = Nokogiri::XML(File.read(result[0][:path]))
        first_file_packages = first_file_doc.xpath('//package/@name').map(&:value)
        expect(first_file_packages).to eq(%w[Controllers Models])

        second_file_doc = Nokogiri::XML(File.read(result[1][:path]))
        second_file_packages = second_file_doc.xpath('//package/@name').map(&:value)
        expect(second_file_packages).to eq(['Helpers'])
      end

      it 'preserves package structure and content' do
        result = splitter.split(packages_per_file: 1)

        first_file_doc = Nokogiri::XML(File.read(result[0][:path]))
        controller_package = first_file_doc.at_xpath('//package[@name="Controllers"]')

        expect(controller_package['line-rate']).to eq('0.98')

        classes = controller_package.xpath('.//class')
        expect(classes.size).to eq(1)
        expect(classes.first['name']).to eq('ApplicationController')
        expect(classes.first['filename']).to eq('app/controllers/application_controller.rb')

        lines = classes.first.xpath('.//line')
        expect(lines.size).to eq(2)
        expect(lines.first['number']).to eq('1')
        expect(lines.first['hits']).to eq('100')
      end
    end

    describe 'edge cases' do
      let(:empty_coverage_xml) do
        <<~XML
          <?xml version='1.0'?>
          <!DOCTYPE coverage SYSTEM "http://cobertura.sourceforge.net/xml/coverage-04.dtd">
          <coverage line-rate="0" lines-covered="0" lines-valid="0" complexity="0" version="0" timestamp="0">
            <sources>
              <source>/builds/gitlab-org/gitlab</source>
            </sources>
            <packages>
            </packages>
          </coverage>
        XML
      end

      let(:empty_temp_file) do
        file = Tempfile.new(['empty_coverage', '.xml'])
        file.write(empty_coverage_xml)
        file.close
        file
      end

      after do
        empty_temp_file.unlink if empty_temp_file
      end

      it 'handles XML with no packages' do
        empty_splitter = described_class.new(empty_temp_file.path)
        result = empty_splitter.split

        expect(result).to be_empty
      end

      it 'handles very large packages_per_file value' do
        result = splitter.split(packages_per_file: 100)

        expect(result.size).to eq(1)
        expect(result.first[:package_count]).to eq(3)
      end
    end
  end
end
