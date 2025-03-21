# frozen_string_literal: true

URI.singleton_class.prepend(Gitlab::Patch::Uri::ClassMethods)

# Configure default URI parser for backward compatibility
if URI.const_defined?(:DEFAULT_PARSER) && !URI::DEFAULT_PARSER.is_a?(URI::RFC2396_Parser)
  URI.const_set(:ORIGINAL_DEFAULT_PARSER, URI::DEFAULT_PARSER) unless URI.const_defined?(:ORIGINAL_DEFAULT_PARSER)

  # Replace the default parser with RFC2396 parser
  URI.send(:remove_const, :DEFAULT_PARSER)
  URI.const_set(:DEFAULT_PARSER, URI::RFC2396_Parser.new)
end
