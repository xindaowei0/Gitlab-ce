# frozen_string_literal: true

module Ci
  class UpdatePipelineVariablesMinimumOverrideRole
    attr_reader :only_ids, :exclude_ids

    NO_ONE_ALLOWED_ROLE = 1
    INPUT_ID_LIMIT = 1000

    def initialize(only_group_ids: nil, output_stream: $stdout)
      @only_group_ids = parse_group_ids(only_group_ids)
      @output_stream = output_stream
    end

    def execute
      if valid_configuration?
        @output_stream.puts start_message

        migrate!

        @output_stream.puts finish_message
      else
        @output_stream.puts configuration_error_banner
      end
    end

    private

    def migrate!
      @only_group_ids.each do |group_id|
        parent_group = Group.find(group_id)

        parent_group.self_and_descendants.each_batch do |batch_group|
          ProjectCiCdSetting.where(namespace: batch_group)
            .where.not(pipeline_variables_minimum_override_role: NO_ONE_ALLOWED_ROLE)
            .where('NOT EXISTS (?)', projects_with_pipeline_variables)
            .each_batch do |batch_settings|
              batch_settings.update_all(pipeline_variables_minimum_override_role: NO_ONE_ALLOWED_ROLE)
            end
        end
      end
    end

    def projects_with_pipeline_variables
      ProjectsWithPipelineVariables
        .where("projects_with_pipeline_variables.project_id = project_ci_cd_settings.project_id")
        .select(1)
    end

    def parse_group_ids(ids_string)
      return [] if ids_string.blank?

      ids_string.split(',')
        .map(&:strip)
        .map(&:to_i)
        .uniq
    end

    def valid_configuration?
      @only_group_ids.present? &&
        @only_group_ids.size <= INPUT_ID_LIMIT
    end

    def start_message
      "\nMigrating project(s) in groups...\n\n"
    end

    def finish_message
      "\nMigration complete.\n\n"
    end

    def configuration_error_banner
      error = if @only_group_ids.size > INPUT_ID_LIMIT 
                "must contain less than #{INPUT_ID_LIMIT} items"
              else
                "cannot both be set"
              end

      banner("ERROR: ONLY_GROUP_IDS #{error}, try again.")
    end

    def banner(message)
      output = []
      output << "##########"
      output << "#"
      output << "# #{message}"
      output << "#"
      output << "##########"
      output.join("\n")
    end
  end
end
