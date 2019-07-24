# frozen_string_literal: true

class PrometheusMetricsFinder
  attr_reader :project, :group, :title, :y_label

  def initialize(project: nil, group: nil, title: nil, y_label: nil)
    @project = project
    @group = group
    @title = title
    @y_label = y_label
  end

  def execute
    PrometheusMetric
      .for_project(project)
      .for_group(group)
      .for_title(title)
      .for_y_label(y_label)
  end
end
