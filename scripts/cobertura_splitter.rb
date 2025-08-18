#!/usr/bin/env ruby
# frozen_string_literal: true

# Splits large Cobertura XML files into smaller chunks for GitLab's 10MB limit
# Usage: ruby scripts/split_cobertura_coverage.rb coverage/coverage.xml

require 'nokogiri'

class CoberturaSplitter
  def initialize(input_file)
    @input_file = input_file
    @doc = Nokogiri::XML(File.read(input_file))
  end

  def split(packages_per_file: 10)
    packages = @doc.xpath('//package')
    package_chunks = packages.each_slice(packages_per_file).to_a
    base_dir = File.dirname(@input_file)

    output_files = []

    package_chunks.each_with_index do |chunk, index|
      output_file = File.join(base_dir, "coverage-#{index}.xml")

      builder = create_xml_builder(chunk)
      File.write(output_file, builder.to_xml)

      file_size = (File.size(output_file) / 1024.0 / 1024.0).round(1)
      output_files << {
        path: output_file,
        size_mb: file_size,
        package_count: chunk.size
      }
    end

    output_files
  end

  private

  def create_xml_builder(package_chunk)
    Nokogiri::XML::Builder.new(encoding: 'UTF-8') do |xml|
      xml.doc.create_internal_subset('coverage', nil, 'http://cobertura.sourceforge.net/xml/coverage-04.dtd')

      attrs = @doc.root.attributes.transform_values(&:value)
      xml.coverage(attrs) do
        xml.sources do
          @doc.xpath('//source').each { |source| xml.source source.text }
        end
        xml.packages do
          package_chunk.each { |package| xml << package.to_xml }
        end
      end
    end
  end
end

if __FILE__ == $PROGRAM_NAME
  input_file = ARGV[0]

  unless input_file && File.exist?(input_file)
    puts "Usage: ruby scripts/split_cobertura_coverage.rb <coverage.xml>"
    exit 1
  end

  puts "Splitting #{input_file}..."

  splitter = CoberturaSplitter.new(input_file)
  output_files = splitter.split

  puts "Found packages, created #{output_files.size} files:"
  output_files.each do |file_info|
    puts "  #{File.basename(file_info[:path])}: #{file_info[:size_mb]}MB (#{file_info[:package_count]} packages)"
  end
end
