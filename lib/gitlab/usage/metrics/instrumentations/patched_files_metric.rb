# frozen_string_literal: true

module Gitlab
  module Usage
    module Metrics
      module Instrumentations
        class PatchedFilesMetric < GenericMetric
          value do
            patched_files
          end

          private

          def package_name
            Gitlab.ee? ? 'gitlab-ee' : 'gitlab-ce'
          end

          def patched_files
            output, _ = Open3.capture2("rpm --verify #{package_name}")
            return if output.include?('is not installed')

            take_lines(output, 20)
          rescue # rubocop:disable Style/RescueStandardError -- Open3.capture2 can raise an exception
          end

          def take_lines(string, lines)
            string.each_line.reject do |line|
              line.ends_with?("/db/structure.sql\n") ||
                line.include?('/lib/ruby/gems/')
            end.take(lines).join
          end
        end
      end
    end
  end
end
