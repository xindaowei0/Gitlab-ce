# frozen_string_literal: true

module Tooling
  module Danger
    module ComplianceControls
      YAML_PATH = 'ee/config/compliance_management/compliance_controls.yml'
      PROJECT_FIELDS_PATH = 'ee/lib/compliance_management/compliance_requirements/project_fields.rb'
      SCHEMA_PATH = 'ee/app/validators/json_schemas/compliance_requirements_control_expression.json'
      CONTROLS_PATH = 'ee/config/compliance_management/requirement_controls.json'

      COMPLIANCE_CONTROLS_WARNING = <<~MSG
        ## ⚠️ Compliance Controls Update Incomplete

        This merge request contains changes to compliance controls but may be missing required steps.
        Please ensure all necessary files are updated and the schema is regenerated.
      MSG

      GENERATE_COMMAND = '`bin/rake compliance_management:control_schema:generate`'

      def check_compliance_controls
        return if helper.stable_branch?

        yaml_modified = helper.modified_files.include?(YAML_PATH)
        project_fields_modified = helper.modified_files.include?(PROJECT_FIELDS_PATH)
        schema_modified = helper.modified_files.include?(SCHEMA_PATH)
        controls_modified = helper.modified_files.include?(CONTROLS_PATH)

        # No compliance-related changes
        return unless yaml_modified || project_fields_modified || schema_modified || controls_modified

        messages = []
        check_yaml_without_fields(yaml_modified, project_fields_modified, messages)
        check_fields_without_yaml(yaml_modified, project_fields_modified, messages)
        check_missing_regeneration(yaml_modified, project_fields_modified, schema_modified, controls_modified, messages)
        check_direct_json_modifications(yaml_modified, schema_modified, controls_modified, messages)

        return unless messages.any?

        warn COMPLIANCE_CONTROLS_WARNING
        markdown messages.join("\n")
      end

      private

      def check_yaml_without_fields(yaml_modified, project_fields_modified, messages)
        return unless yaml_modified && !project_fields_modified

        yaml_diff = helper.diff_for_file(YAML_PATH)
        return unless yaml_diff && yaml_diff =~ /field_method:\s*(\w+)/

        new_yaml_methods = yaml_diff.scan(/field_method:\s*(\w+)/).flatten
        return if new_yaml_methods.empty?

        messages << "* New control methods added to YAML, but `ProjectFields` class wasn't modified. " \
          "Make sure to implement: #{new_yaml_methods.join(', ')}"
      end

      def check_fields_without_yaml(yaml_modified, project_fields_modified, messages)
        return unless project_fields_modified && !yaml_modified

        project_fields_diff = helper.diff_for_file(PROJECT_FIELDS_PATH)
        return unless project_fields_diff && project_fields_diff =~ /def\s+(\w+)[?!]?/

        new_methods = project_fields_diff.scan(/def\s+(\w+)[?!]?/).flatten
        return if new_methods.empty?

        messages << "* New methods in `ProjectFields`, but YAML wasn't updated. " \
          "Make sure to add them to #{YAML_PATH}"
      end

      def check_missing_regeneration(
        yaml_modified, project_fields_modified,
        schema_modified, controls_modified, messages)
        source_modified = yaml_modified || project_fields_modified
        generated_modified = schema_modified && controls_modified

        return unless source_modified && !generated_modified

        messages << "* Changes to compliance controls detected, but generated JSON files " \
          "weren't updated. Run: #{GENERATE_COMMAND}"
      end

      def check_direct_json_modifications(yaml_modified, schema_modified, controls_modified, messages)
        json_modified = schema_modified || controls_modified

        return unless json_modified && !yaml_modified

        messages << "* Generated JSON files were modified directly. These should only be " \
          "updated by running the schema generator."
      end
    end
  end
end
