# frozen_string_literal: true

module Gitlab
  module Ci
    class Config
      module External
        module Header
          class Mapper
            ##
            # Header-specific matcher that reuses the core matching logic
            # but only matches header-compatible file types
            class Matcher < ::Gitlab::Ci::Config::External::Mapper::Matcher
              private

              # Override to provide header-specific file classes
              def file_classes
                [
                  External::Header::File::Local,
                  External::Header::File::Remote
                ]
              end
              strong_memoize_attr :file_classes

              # Override error messages to be header-specific
              def process_without_instrumentation(locations)
                locations.map do |location|
                  matching = file_classes.map do |file_class|
                    file_class.new(location, context)
                  end.select(&:matching?)

                  if matching.one?
                    matching.first
                  elsif matching.empty?
                    raise External::Mapper::AmbigiousSpecificationError,
                      "`#{masked_location(location.to_json)}` does not have a valid subkey for header include. " \
                        "Valid subkeys are: `#{file_subkeys.join('`, `')}`"
                  else
                    raise External::Mapper::AmbigiousSpecificationError,
                      "Each header include must use only one of: `#{file_subkeys.join('`, `')}`"
                  end
                end
              end
            end
          end
        end
      end
    end
  end
end
