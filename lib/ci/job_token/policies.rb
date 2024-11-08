# frozen_string_literal: true

module Ci
  module JobToken
    module Policies
      POLICIES = [
        {
          id: :read_containers,
          description: 'JobToken|Read all container images in a project',
          category: 'JobToken|Containers'
        },
        {
          id: :admin_containers,
          description: 'JobToken|CRUD all container images in a project',
          category: 'JobToken|Containers'
        },
        {
          id: :read_deployments,
          description: 'JobToken|Read all deployments in a project',
          category: 'JobToken|CRUD all deployments in a project'
        },
        {
          id: :admin_deployments,
          description: 'JobToken|Admin deployments',
          category: 'JobToken|Deployments'
        },
        {
          id: :read_environments,
          description: 'JobToken|Read all environments in a project',
          category: 'JobToken|Environments'
        },
        {
          id: :admin_environments,
          description: 'JobToken|CRUD + Stop all environments in a project',
          category: 'JobToken|Environments'
        },
        {
          id: :read_jobs,
          description: 'JobToken|Read all job metadata and artifacts',
          category: 'JobToken|Jobs'
        },
        {
          id: :admin_jobs,
          description: 'JobToken|Read all job metadata, upload artifacts and update the pipeline status',
          category: 'JobToken|Jobs'
        },
        {
          id: :read_packages,
          description: 'JobToken|Read, create and delete packages',
          category: 'JobToken|Packages'
        },
        {
          id: :admin_packages,
          description: 'JobToken|Admin packages',
          category: 'JobToken|Packages'
        },
        {
          id: :read_releases,
          description: 'JobToken|Read all releases in a project',
          category: 'JobToken|Releases'
        },
        {
          id: :admin_releases,
          description: 'JobToken|CRUD all releases in a project',
          category: 'JobToken|Releases'
        },
        {
          id: :read_secure_files,
          description: 'JobToken|Read all secure files in a project',
          category: 'JobToken|Secure Files'
        },
        {
          id: :admin_secure_files,
          description: 'JobToken|CRUD all secure files in a project',
          category: 'JobToken|Secure Files'
        },
        {
          id: :read_terraform_state,
          description: 'JobToken|Read all terraform state files/version',
          category: 'JobToken|Terraform State'
        },
        {
          id: :admin_terraform_state,
          description: 'JobToken|CRUD all terraform state files/versions',
          category: 'JobToken|Terraform State'
        }
      ].freeze

      class << self
        def all_policies
          POLICIES.map do |policy|
            {
              id: policy[:id],
              description: s_(policy[:description]),
              category: s_(policy[:category])
            }
          end
        end
      end
    end
  end
end
