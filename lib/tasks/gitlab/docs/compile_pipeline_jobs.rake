# frozen_string_literal: true

namespace :gitlab do
  namespace :docs do
    desc "Generate pipeline job docs from config files"
    task :compile_pipeline_jobs do
      require_relative '../../../../tooling/docs/pipeline_jobs_renderer'

      config_files = Dir[Rails.root.join('.gitlab-ci.yml'), Rails.root.join('.gitlab/ci/**.yml')]
      content = Docs::PipelineJobsRenderer.new(config_files).render

      target = "doc/development/pipelines/jobs.md"

      File.write(Rails.root.join(target), content)

      puts "CI job docs compiled to #{target}."
    end

    task :check_pipeline_jobs do
      require_relative '../../../../tooling/docs/pipeline_jobs_renderer'
      path = Rails.root.join("doc/development/pipelines/jobs.md")

      config_files = Dir[Rails.root.join('.gitlab-ci.yml'), Rails.root.join('.gitlab/ci/**.yml')]
      contents = Docs::PipelineJobsRenderer.new(config_files).render
      doc = File.read(path)

      if doc == contents
        puts "INFO: Pipeline jobs documentation is up to date."
      else
        warn <<~ERR
        #{COLOR_CODE_RED}ERROR: Pipeline jobs documentation is outdated!#{COLOR_CODE_RESET}
        To update the pipeline jobs documentation, either:

        - Run `bin/rake gitlab:docs:compile_pipelines_jobs` and commit the changes to this branch.
        - Have a technical writer resolve the issue.
        ERR
        abort
      end
    end
  end
end
