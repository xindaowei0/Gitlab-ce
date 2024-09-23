# frozen_string_literal: true

require 'parallel'
require 'gettext/po'
require 'gettext/po_entry'
require 'gettext/tools/xgettext'
require 'gettext/tools/parser/erb'
require 'gettext/tools/parser/ruby'
require 'json'
require 'open3'

module GetText
  class POEntry
    class Formatter
      def make_reference_link(reference)
        reference_parts = reference.sub(%r{.*/gitlab-development-kit/gitlab/}, '').split(':')
        reference_parts[0] = reference_parts[0].delete_prefix('/') if reference_parts[0].start_with?('/')
        "https://gitlab.com/gitlab-org/gitlab/-/blame/master/#{reference_parts[0]}#L#{reference_parts[1]}"
      end

      def format_reference_comment
        formatted_reference = +''
        # Limits the number of references to 20 as some strings are used several hundred times
        max_reference_length = 20
        if @options[:use_one_line_per_reference]
          @entry.references&.each_with_index do |reference, index|
            break if index >= max_reference_length

            formatted_reference << "#{REFERENCE_COMMENT_MARK} #{make_reference_link(reference)}\n"
          end
        else
          max_line_width = @options[:max_line_width]
          if !@entry.references.nil? && !@entry.references.empty?
            formatted_reference << REFERENCE_COMMENT_MARK
            line_width = 2
            @entry.references&.each_with_index do |reference, index|
              break if index >= max_reference_length

              if max_line_width > 0 &&
                  line_width + reference.size > max_line_width
                formatted_reference << "\n"
                formatted_reference << "#{REFERENCE_COMMENT_MARK} #{make_reference_link(reference)}"
                line_width = 3 + reference.size
              else
                formatted_reference << " #{make_reference_link(reference)}"
                line_width += 1 + reference.size
              end
            end
            formatted_reference << "\n"
          end
        end

        formatted_reference
      end
    end
  end
end

module Tooling
  class GettextExtractor < GetText::Tools::XGetText
    class HamlParser < GetText::RubyParser
      require 'hamlit/engine'
      def parse_source(source)
        super(Hamlit::Engine.new.call(source))
      end
    end

    def initialize(
      backend_glob: "{ee/,}{app,lib,config,locale}/**/*.{rb,erb,haml}",
      glob_base: nil,
      package_name: 'gitlab',
      package_version: '1.0.0'
    )
      super()
      @backend_glob = backend_glob
      @package_name = package_name
      @glob_base = glob_base || Dir.pwd
      @package_version = package_version
      # Ensure that the messages are ordered by id
      @po_order = :msgid
      @po_format_options = {
        # No line breaks within a message
        max_line_width: -1,
        # Do not print references to files
        include_reference_comment: true,
        # Print one line per reference
        use_one_line_per_reference: true
      }
    end

    def parse(_paths)
      po = GetText::PO.new
      parse_backend_files.each do |po_entry|
        merge_po_entries(po, po_entry)
      end
      parse_frontend_files.each do |po_entry|
        merge_po_entries(po, po_entry)
      end
      po
    end

    # Overrides method from GetText::Tools::XGetText
    # This makes a method public and passes in an empty array of paths,
    # as our overidden "parse" method needs no paths
    def generate_pot
      super([])
    end

    private

    # Overrides method from GetText::Tools::XGetText
    # in order to remove revision dates, as we check in our locale/gitlab.pot
    def header_content
      super.gsub(/^POT?-(?:Creation|Revision)-Date:.*\n/, '')
    end

    def merge_po_entries(po, po_entry)
      existing_entry = po[po_entry.msgctxt, po_entry.msgid]
      po_entry = existing_entry.merge(po_entry) if existing_entry

      po[po_entry.msgctxt, po_entry.msgid] = po_entry
    end

    def parse_backend_file(path)
      source = ::File.read(path)
      # Do not bother parsing files not containing `_(`
      # All of our translation helpers, _(, s_(), N_(), etc.
      # contain it. So we can skip parsing files not containing it
      return [] unless source.include?('_(')

      case ::File.extname(path)
      when '.rb'
        GetText::RubyParser.new(path).parse_source(source)
      when '.haml'
        HamlParser.new(path).parse_source(source)
      when '.erb'
        GetText::ErbParser.new(path).parse
      else
        raise NotImplementedError
      end
    end

    def parse_backend_files
      files = Dir.glob(File.join(@glob_base, @backend_glob))
      Parallel.flat_map(files) { |item| parse_backend_file(item) }
    end

    def parse_frontend_files
      results, status = Open3.capture2('node scripts/frontend/extract_gettext_all.js --all')
      raise StandardError, "Could not parse frontend files" unless status.success?

      # rubocop:disable Gitlab/Json
      JSON.parse(results)
          .values
          .flatten(1)
          .collect { |entry| create_po_entry(*entry) }
      # rubocop:enable Gitlab/Json
    end
  end
end
