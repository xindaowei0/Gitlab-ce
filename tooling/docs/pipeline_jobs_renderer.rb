# frozen_string_literal: true

require 'erb'

module Docs
  class PipelineJobsRenderer
    KEYWORDS = %w[stages default workflow variables include].freeze
    HEADER = <<~MARKDOWN
      ---
      stage: none
      group: Development Analytics
      info: Any user with at least the Maintainer role can merge updates to this content. For details, see https://docs.gitlab.com/ee/development/development_processes.html#development-guidelines-review.
      ---

      # GitLab project pipeline jobs

      The GitLab project pipeline configuration defines {amount} distinct jobs. They are defined in YAML files found in `.gitlab/ci/`.

      The conditions determining when and how these jobs run are defined in the `.gitlab/ci/rules.gitlab-ci.yml` file.
    MARKDOWN

    Job = Struct.new(:name, :source, :description, keyword_init: true) do
      def description_or_fallback
        return "_None._" if description.nil? || description.empty?

        description.strip.gsub(/>/, '&gt;').gsub(/\n\n/, ' <br> ').tr("\n", ' ').gsub(/[=-]+/) { |a| a[0] }
      end

      def category_name
        file_basename
          .titleize
          .gsub(/qa/i, 'QA')
          .gsub(/as if foss/i, 'FOSS')
          .gsub(/aigw/i, 'AI Gateway')
          .gsub(/yaml/i, 'YAML')
          .gsub(/graphql/i, 'GraphQL')
      end

      def file_basename
        File.basename(source).split('.').first
      end
    end

    def initialize(files = [])
      @files = files
    end

    def render
      jobs = jobs_by_category
      <<~MARKDOWN
        #{header(job_count: jobs.values.flatten.size)}
        #{jobs.map { |category, jobs| render_category(category, jobs) }.join('')}
      MARKDOWN
    end

    def render_category(category, jobs)
      path = Pathname.new(jobs.first.source).relative_path_from(Rails.root)

      <<~MARKDOWN
      ## #{category}

      See [`#{path}`](https://gitlab.com/gitlab-org/gitlab/-/tree/master/#{path}).

      #{table(jobs)}
      MARKDOWN
    end

    private

    def header(job_count:)
      HEADER.gsub('{amount}', job_count.to_s)
    end

    def jobs_by_category
      jobs = @files.flat_map { |file| parse(file) }

      jobs.group_by(&:category_name).sort.to_h
    end

    def table(jobs)
      table_body = jobs.sort_by(&:name).map do |job|
        "| `#{job.name}` | #{job.description_or_fallback} |"
      end.join("\n")

      <<~MARKDOWN
        | Name | Description |
        | ---- | ----------- |
        #{table_body}
      MARKDOWN
    end

    def parse(filename)
      content = File.read(filename)

      jobs = []

      is_in_comments = false
      comments = []

      content.lines.each do |line|
        if line.start_with?('#')
          comments = [] unless is_in_comments
          is_in_comments = true
          comments << line.sub(/\A#+\s*/, '').strip
        elsif is_in_comments && !line.strip.empty?
          is_in_comments = false
        end

        match = line.match(/^(?!\s)([^#]+):($|\s*#)/)
        next unless match

        job = Job.new(name: match[1], source: filename, description: comments.join("\n"))
        comments = []

        next if KEYWORDS.include?(job.name) || job.name.start_with?('.')

        jobs << job
      end

      jobs
    end
  end
end
