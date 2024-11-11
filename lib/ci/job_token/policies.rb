# frozen_string_literal: true

module Ci
  module JobToken
    module Policies
      POLICIES = [
        {
          value: :containers,
          text: 'Containers',
          description: 'Containers category',
          policies: [
            {
              value: :read_containers,
              type: :read, text: 'Read',
              description: 'Read all container images in a project'
            },
            {
              value: :admin_containers,
              type: :admin,
              text: 'Read and write',
              description: 'CRUD all container images in a project'
            }
          ]
        },
        {
          value: :deployments,
          text: 'Deployments',
          description: 'Deployments category',
          policies: [
            { value: :read_deployments, type: :read, text: 'Read', description: 'Read all deployments in a project' },
            { value: :admin_deployments, type: :admin, text: 'Read and write', description: 'Admin deployments' }
          ]
        },
        {
          value: :environments,
          text: 'Environments',
          description: 'Environments category',
          policies: [
            { value: :read_environments, type: :read, text: 'Read', description: 'Read all environments in a project' },
            {
              value: :admin_environments,
              type: :admin,
              text: 'Read and write',
              description: 'CRUD + Stop all environments in a project'
            }
          ]
        },
        {
          value: :jobs,
          text: 'Jobs',
          description: 'Jobs category',
          policies: [
            { value: :read_jobs, type: :read, text: 'Read', description: 'Read all job metadata and artifacts' },
            {
              value: :admin_jobs,
              type: :admin,
              text: 'Read and write',
              description: 'Read all job metadata, upload artifacts and update the pipeline status'
            }
          ]
        },
        {
          value: :packages,
          text: 'Packages',
          description: 'Packages category',
          policies: [
            { value: :read_packages, type: :read, text: 'Read', description: 'Read, create and delete packages' },
            { value: :admin_packages, type: :admin, text: 'Read and write', description: 'Admin packages' }
          ]
        },
        {
          value: :releases,
          text: 'Releases',
          description: 'Releases category',
          policies: [
            { value: :read_releases, type: :read, text: 'Read', description: 'Read all releases in a project' },
            {
              value: :admin_releases,
              type: :admin,
              text: 'Read and write',
              description: 'CRUD all releases in a project'
            }
          ]
        },
        {
          value: :secure_files,
          text: 'Secure files',
          description: 'Secure files category',
          policies: [
            { value: :read_secure_files, type: :read, text: 'Read', description: 'Read all secure files in a project' },
            {
              value: :admin_secure_files,
              type: :admin,
              text: 'Read and write',
              description: 'CRUD all secure files in a project'
            }
          ]
        },
        {
          value: :terraform_state,
          text: 'Terraform state',
          description: 'Terraform state category',
          policies: [
            {
              value: :read_terraform_state,
              type: :read,
              text: 'Read',
              description: 'Read all terraform state files/version'
            },
            {
              value: :admin_terraform_state,
              type: :admin,
              text: 'Read and write',
              description: 'CRUD all terraform state files/versions'
            }
          ]
        }
      ].freeze

      class << self
        def policy_categories
          POLICIES
        end

        def all_policies
          POLICIES.flat_map { |category| category[:policies] }
        end
      end
    end
  end
end
