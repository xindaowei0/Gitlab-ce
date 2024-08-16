# frozen_string_literal: true

module ClickHouse
  module Models
    module Ci
      class FinishedPipelinesDaily < ClickHouse::Models::BaseModel
        def self.table_name
          'ci_finished_pipelines_daily'
        end

        def self.for_project(project)
          new.for_project(project)
        end

        def self.by_status(statuses)
          new.by_status(statuses)
        end

        def self.group_by_status
          new.group_by_status
        end

        def for_project(project)
          where(path: project.project_namespace.traversal_path)
        end

        def by_status(statuses)
          where(status: statuses)
        end

        def group_by_status
          group([@query_builder.table[:status]])
        end

        def count_function
          Arel::Nodes::NamedFunction.new('countMerge', [@query_builder.table[:count_pipelines]])
        end
      end
    end
  end
end
