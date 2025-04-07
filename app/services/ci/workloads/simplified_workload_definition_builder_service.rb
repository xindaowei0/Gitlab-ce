# frozen_string_literal: true

module Ci
  module Workloads
    # This class knows how to take a minimal set of attributes and construct a Workload with a valid CI job yaml
    # definition. It will in future be able to construct the definitions for other ways of running a workload (e.g. CI
    # steps)
    class SimplifiedWorkloadDefinitionBuilderService
      attr_accessor :image,
        :source,
        :commands,
        :variables,
        :artifacts_paths,
        :reports,
        :dast_site_profile,
        :dast_scanner_profile,
        :dast_tags,
        :branch,
        :create_branch,
        :timeout

      def initialize(project:, current_user:)
        @project = project
        @current_user = current_user

        # All workloads default to 2 hours but can be overriden
        @timeout = 2.hours

        # We default to creating a branch but it can be disabled
        @create_branch = true
      end

      def build
        # TODO: We now need to pass the branch into Workload object
        ::Ci::Workloads::WorkloadDefinition.new(job)
      end

      def job
        result = {
          image: image,
          timeout: timeout && "#{timeout} seconds",
          variables: variables_without_expand,
          script: commands,
        }

        result[:artifacts] = { paths: artifacts_paths } if artifacts_paths.present?

        result
      end

      def variables_without_expand
        # We set expand: false so that there is no way for user inputs (e.g. the goal) to expand out other variables
        variables.transform_values do |v|
          { value: v, expand: false }
        end
      end
    end
  end
end
