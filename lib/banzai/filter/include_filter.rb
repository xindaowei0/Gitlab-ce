# frozen_string_literal: true

module Banzai
  module Filter
    # detect an include / transclusion syntax. Include the specified file, replacing
    # the existing include instruction.
    # Recursively handle includes, up to a limit.
    # Only supports markdown.
    # Only supports wikis or repository files.
    # Based on lib/gitlab/asciidoc/include_processor.rb
    # max_includes, max-include-depth, allow-uri-read
    class IncludeFilter < HTML::Pipeline::TextFilter
      def call
        # don't truncate if it's a :blob and no limit is set
#         return text if context[:text_source] == :blob && !context.key?(:limit)
#
#         limit = context[:limit] || CHARACTER_COUNT_LIMIT

        file = 'test.md'


        text
      end

      private

      def include_allowed?(filename)
      end

      def target_http?(target)
      end

      def read_content(filename)
      #   return included_content[filename] if included_content.key?(filename)
      #
      #   included_content[filename] = if target_http?(filename)
      #                                  read_uri(filename)
      #                                else
      #                                  read_blob(ref, filename)
      #                                end
      end

      # Gets a Blob at a path for a specific revision.
      # This method will check that the Blob exists and contains readable text.
      #
      # revision - The String SHA1.
      # path     - The String file path.
      #
      # Returns a string containing the blob content
      def read_blob(ref, filename)
      #   blob = repository&.blob_at(ref, filename)
      #
      #   raise NoData, 'Blob not found' unless blob
      #   raise NoData, 'File is not readable' unless blob.readable_text?
      #
      #   blob.data
      end

      def read_uri(uri)
      #   r = Gitlab::HTTP.get(uri)
      #
      #   raise NoData, uri unless r.success?
      #
      #   r.body
      end

      # Resolves the given relative path of file in repository into canonical
      # path based on the specified base_path.
      #
      # Examples:
      #
      #   # File in the same directory as the current path
      #   resolve_relative_path("users.adoc", "doc/api/README.adoc")
      #   # => "doc/api/users.adoc"
      #
      #   # File in the same directory, which is also the current path
      #   resolve_relative_path("users.adoc", "doc/api")
      #   # => "doc/api/users.adoc"
      #
      #   # Going up one level to a different directory
      #   resolve_relative_path("../update/7.14-to-8.0.adoc", "doc/api/README.adoc")
      #   # => "doc/update/7.14-to-8.0.adoc"
      #
      # Returns a String
      def resolve_relative_path(path, base_path)
      #   p = Pathname(base_path)
      #   p = p.dirname unless p.extname.empty?
      #   p += path
      #
      #   p.cleanpath.to_s
      end

      def current_commit
        # cache[:current_commit] ||= context[:commit] || repository&.commit(ref)
      end

      def ref
        # context[:ref] || repository&.root_ref
      end

      def requested_path
        # cache[:requested_path] ||= Addressable::URI.unescape(context[:requested_path])
      end

      def uri_type(path)
        # cache[:uri_types][path] ||= current_commit&.uri_type(path)
      end
    end
  end
end
