# frozen_string_literal: true

module Gitlab
  module Ci
    module Parsers
      module Coverage
        module Documents
          class JacocoDocument < Nokogiri::XML::SAX::Document
            GO_SOURCE_PATTERN = '/usr/local/go/src'
            MAX_SOURCES = 100
            PATH_TAGS = %w[group package sourcefile].freeze

            def initialize(coverage_report, project_path, worktree_paths)
              @coverage_report = coverage_report
              @project_path = project_path
              @paths = worktree_paths&.to_set

              @current_path_array = []
              @parsed_lines = []
              @sources = []
            end

            def error(error)
              raise Jacoco::InvalidXMLError, "XML parsing failed with error: #{error}"
            end

            def start_element(node_name, attrs = [])
              return unless node_name

              self.node_name = node_name
              node_attrs = attrs.to_h

              if PATH_TAGS.include?(node_name) && node_attrs["name"].present?
                current_path_array << unixify(node_attrs["name"])
              elsif node_name == 'line'
                parsed_lines << parse_line(node_attrs)
              end
            end

            def end_element(node_name)
              # remove the element from the current path, as if leaving
              return unless PATH_TAGS.include?(node_name)

              current_path_array.pop
            end

            private

            attr_accessor :coverage_report, :project_path, :paths, :sources, :node_name, :filename, :parsed_lines,
              :current_path_array

            def parse_line(node_attrs)
              coverage_data = { node_attrs.fetch('nr').to_i => node_attrs.fetch('ci').to_i }
              coverage_report.add_file(current_path, coverage_data)
            rescue StandardError
              raise Jacoco::InvalidLineInformationError, "Line information had invalid values"
            end

            def current_path
              File.join(current_path_array)
            end

            def unixify(path)
              path.tr('\\', '/')
            end
          end
        end
      end
    end
  end
end
