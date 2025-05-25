# frozen_string_literal: true

require 'json'
require 'time'

module Gitlab
  module Orchestrator
    module Metrics
      class Console
        include Helpers::Output

        DEFAULT_GRAPH_WIDTH = 80
        GRAPH_HEIGHT = 20
        MIN_GRAPH_WIDTH = 40
        MAX_GRAPH_WIDTH = 120

        def initialize(metrics_file, data_points: nil, max_width: nil)
          @metrics_file = metrics_file
          @data_points = data_points || 0
          @max_width = max_width || 0
        end

        def generate(metric_type)
          log("Generating graphs for #{metric_type} metrics", :info, bright: true)

          if data.empty?
            log("No metrics data found in #{metrics_file}", :warn)
            return
          end

          metric_name = metric_type.upcase
          limit_key = "#{metric_type}-limits"
          unit = metric_type == 'cpu' ? "m" : "Mi"

          log("🎯 #{metric_name} USAGE GRAPHS", :info, bright: true)
          log("=" * 60, :info, bright: true)
          log("Generated at: #{Time.now.strftime('%Y-%m-%d %H:%M:%S')}", :info, bright: true)

          data.each do |pod_name, pod_data|
            metrics = pod_data["metrics"] || []

            if metrics.empty?
              log("\n❌ No metrics available for pod: #{pod_name}", :error)
              next
            end

            selected_metrics = data_points != 0 ? metrics.last(data_points) : metrics
            values = selected_metrics.map { |m| m[metric_type] }
            limit = pod_data[limit_key]
            title = "#{metric_name} Usage - Pod: #{pod_name}"

            generate_ascii_graph(values, title, unit, limit)
          end
        end

        private

        attr_reader :metrics_file, :data_points, :max_width

        def data
          @data ||= load_metrics
        end

        def graph_width
          return @graph_width if @graph_width
          return @graph_width = [[max_width, MIN_GRAPH_WIDTH].max, MAX_GRAPH_WIDTH].min if max_width.positive?

          width = IO.console.winsize[1]
          # Fallback to default if detection failed
          width = DEFAULT_GRAPH_WIDTH if width <= 0

          @graph_width = [[width, MIN_GRAPH_WIDTH].max, MAX_GRAPH_WIDTH].min
        end

        def load_metrics
          raise("Metrics file not found at #{metrics_file}") unless File.exist?(metrics_file)

          JSON.parse(File.read(metrics_file))
        end

        # rubocop:disable Metrics/AbcSize, Metrics/PerceivedComplexity, Metrics/CyclomaticComplexity
        def generate_ascii_graph(values, title, unit, limit = nil)
          return "No data available for #{title}" if values.empty?

          max_val = [values.max, limit || 0].max
          statistics = "Max: #{values.max}#{unit} | Avg: #{(values.sum.to_f / values.length).round(1)}#{unit}"
          statistics = "Limit: #{limit}#{unit} | #{statistics}" if limit.positive?

          log("\n#{title}", :info)
          log("=" * [title.length, statistics.length].max, :info)
          log("Resource does not define limits!", :warn) unless limit.positive?
          log("#{statistics}\n\n")

          # Create graph
          scale = max_val.to_f / GRAPH_HEIGHT

          # Calculate effective graph width (subtract space for Y-axis labels and border)
          y_axis_width = 8
          effective_width = graph_width - y_axis_width

          # Print graph from top to bottom
          GRAPH_HEIGHT.downto(1) do |row|
            threshold = row * scale
            print format("%6.0f ", threshold)
            print "│"

            # Sample values to fit effective width
            sample_size = [values.length, effective_width].min
            step = values.length.to_f / sample_size

            sample_size.times do |i|
              index = (i * step).to_i
              value = values[index]

              if value >= threshold
                # Use different characters based on proximity to limit
                if limit && value > limit * 0.9
                  print "█"  # High usage (>90% of limit)
                elsif limit && value > limit * 0.7
                  print "▓"  # Medium usage (>70% of limit)
                else
                  print "▒"  # Normal usage
                end
              else
                print " "
              end
            end

            # Show limit line
            print " ← LIMIT" if limit && (threshold - (scale / 2)) <= limit && limit <= (threshold + (scale / 2))

            puts
          end

          # X-axis
          print "     0 "
          print "└"
          print "─" * effective_width
          puts "┘"

          # Time labels
          if values.length > 1
            print " " * y_axis_width
            print "#{format_time_ago(values.length)} ago"
            # Calculate remaining space for "now" label
            remaining_space = effective_width - "#{format_time_ago(values.length)} ago".length - 3
            print " " * [remaining_space, 0].max
            print "now"
            puts
          end

          puts
        end
        # rubocop:enable Metrics/AbcSize, Metrics/PerceivedComplexity, Metrics/CyclomaticComplexity

        def format_time_ago(points_back)
          minutes = points_back * 0.5 # Assuming 30-second intervals
          if minutes < 60
            "#{minutes.to_i}m"
          else
            hours = minutes / 60
            "#{hours.round(1)}h"
          end
        end
      end
    end
  end
end
