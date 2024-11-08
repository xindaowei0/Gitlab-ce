# frozen_string_literal: true

module Ci
  module JobToken
    class AuthorizationsCompactor
      attr_reader :allowlist_groups

      RECORD_LIMIT = 20_000

      # This class compacts the entries for a project in Ci::JobToken::Authorization and
      # compacts them into group and project entries so they can fit within the limits
      # of the Ci::JobToken::Allowlist
      #
      # The class is initialized with a project_id and minimum_coverage_percent. Calling
      # .process will execute the compactor.
      #
      # Coverage in this case is the percentage of projects in a group (and subgroups)
      # that are present in the authorization logs
      # For example: if a group and its subgroups contain 100 projects and 50 of those
      # are in the authorization logs, the coverage for that group would be 50 (percent)
      def initialize(project_id, minimum_coverage_percent)
        @project_id = project_id
        @allowlist_groups = []
        @minumum_coverage_percent = minimum_coverage_percent
      end

      def process
        loop do
          # We run compact multiple times if necessary and decrease the
          # minumum_coverage_percent on each iteration
          puts "Running compaction with a #{@minumum_coverage_percent}% coverage minimum"
          compact
          @minumum_coverage_percent -= 10

          # Stop if we hit 10% coverage
          if @minumum_coverage_percent == 10
            puts "Unable to compact authorization list"
            break
          end

          # Stop if the sum of groups and remaining project is less than 200
          next unless (origin_project_ids.count + allowlist_groups.count) <= 200

          ## Creation of allowlist records will happen here
          puts "Authorization list compacted"
          break
        end
      end

      def compact
        origin_project_group_ids.each do |group_id|
          group = ::Group.find(group_id)

          optmimal_group?(group)
        end
      end

      # origin_project_ids are the project_ids of all of the projects that have accessed the given project while the
      # authorization log has been active. all of these projects need to be given access via the allowlist in some way
      def origin_project_ids
        @origin_project_ids ||= Ci::JobToken::Authorization
          .where(accessed_project_id: @project_id)
          .limit(RECORD_LIMIT)
          .pluck(:origin_project_id)
      end

      # origin_project_group_ids are the ids of all of the groups containing the projects listed in origin_project_ids
      def origin_project_group_ids
        Project.where(id: origin_project_ids).limit(RECORD_LIMIT).pluck(:namespace_id).uniq
      end

      # calculate a percent of the group's project ids that exist in the origin_project_ids list
      def calculate_coverage_for_group(group_project_ids)
        intersection = group_project_ids & origin_project_ids
        ((intersection.size.to_f / group_project_ids.size) * 100).round(2)
      end

      def add_group_to_allowlist_groups(group, coverage)
        @allowlist_groups << {
          group_id: group.id,
          group_path: group.full_path,
          coverage: coverage
        }
      end

      def remove_group_project_ids(group_project_ids)
        puts "Removing #{group_project_ids.count} project ids from origin_project_ids"
        @origin_project_ids -= group_project_ids
      end

      def all_group_project_ids(group)
        group_ids = group.self_and_descendants.limit(RECORD_LIMIT).pluck(:id)
        Project.where(namespace_id: group_ids).limit(RECORD_LIMIT).pluck(:id)
      end

      # This method determins the optimal group level for the allowlist based on the given
      # starting group using the following process:
      #  1. For the given group, get ids for all projects that belong to it or any of its ancestors
      #  2. Calculate the coverage percentage for the group (and ancestors)
      #  3. If coverage is above the minimum, recursively check the parent groups to find the highest
      #     level group that is still above the minimum. Once this is determined
      #     1. Add the group to the allowlist_groups array
      #     2. Remove all project ids for that group and its ancestors from the  origin_project_ids list
      #     3. Return true
      #  4. If the coverage is below the minimum, return false to indicate we couldn't find an optimal option
      #     for the given group and minumum_coverage_percent
      def optmimal_group?(group)
        parent = group.parent
        group_project_ids = all_group_project_ids(group)
        coverage = calculate_coverage_for_group(group_project_ids)

        return false unless coverage >= @minumum_coverage_percent

        if parent.nil?
          add_group_to_allowlist_groups(group, coverage)
          remove_group_project_ids(group_project_ids)
          true
        else
          unless optmimal_group?(parent)
            add_group_to_allowlist_groups(group, coverage)
            remove_group_project_ids(group_project_ids)
          end
        end
      end
    end
  end
end
