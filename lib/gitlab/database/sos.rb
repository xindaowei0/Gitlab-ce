# frozen_string_literal: true

# WIP
module Gitlab
  module Database
    module Sos
      TASKS = [
        Sos::DbStatsActivity
      ].freeze

      def self.run(output_file)
        Output.writing(output_file, mode: :directory) do |output|
          TASKS.each { |t| t.new(output).run }
        end
      end
    end
  end
end
