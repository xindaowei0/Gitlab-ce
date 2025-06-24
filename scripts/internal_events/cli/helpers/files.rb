# frozen_string_literal: true

# Helpers related reading/writing definition files
module InternalEventsCli
  module Helpers
    module Files
      MAX_FILENAME_LENGTH = 100

      def prompt_to_save_file(filepath, content)
        cli.say <<~TEXT.chomp
          #{format_info('Preparing to generate definition with these attributes:')}
          #{filepath}
          #{content}
        TEXT

        if File.exist?(filepath)
          cli.error("Oh no! This file already exists!\n")

          return if cli.no?(format_prompt('Overwrite file?'))

          write_to_file(filepath, content, 'update')
        elsif cli.yes?(format_prompt('Create file?'))
          write_to_file(filepath, content, 'create')
        end
      end

      # Updates existing metric definitions to suggested file path
      def prompt_to_update_file(file_path, content, suggested_file_path)
        yield if block_given?

        cli.say <<~TEXT.chomp
          #{format_info('Preparing to update the definition with these attributes:')}
          #{suggested_file_path}
          #{content}
        TEXT

        return unless cli.yes?(format_prompt('Update file?'))

        delete_existing_file(file_path) if suggested_file_path != file_path
        write_to_file(suggested_file_path, content, 'update')
      end

      def file_saved_message(verb, filepath)
        attributes = load_file_content(filepath)

        format_prefix "    ", [
          file_saved_success_message(verb, filepath),
          file_saved_context_message(attributes),
          file_saved_validations_message(attributes)
        ].compact.join("\n")
      end

      def write_to_file(filepath, content, verb)
        File.write(filepath, content)

        file_saved_message(verb, filepath).tap do |_message|
          cli.global.reload_definitions
        end
      end

      def load_file_content(filepath)
        YAML.safe_load(File.read(filepath))
      end

      private

      def file_saved_success_message(verb, filepath)
        "#{format_selection(verb)} #{filepath}"
      end

      def file_saved_context_message(_attributes)
        # Override in definition class
      end

      def file_saved_validations_message(attributes)
        errors = self.class::SCHEMA.validate(attributes)

        return '' unless errors.any?

        <<~TEXT

          #{errors.map { |e| [format_warning('!! WARNING: '), JSONSchemer::Errors.pretty(e)].join }.join("\n")}

          These errors will cause one of the following specs to fail and should be resolved before merging your changes:
            - spec/lib/gitlab/tracking/event_definition_validate_all_spec.rb
            - spec/support/shared_examples/config/metrics/every_metric_definition_shared_examples.rb
        TEXT
      end

      def delete_existing_file(filepath)
        return unless File.exist?(filepath)

        File.delete(filepath)
      end
    end
  end
end
