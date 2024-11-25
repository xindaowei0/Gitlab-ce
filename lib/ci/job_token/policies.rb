# frozen_string_literal: true

module Ci
  module JobToken
    module Policies
      CATEGORIES = {
        containers: { value: :containers, text: 'Containers', description: 'Containers category' },
        deployments: { value: :deployments, text: 'Deployments', description: 'Deployments category' },
        environments: { value: :environments, text: 'Environments', description: 'Environments category' },
        jobs: { value: :jobs, text: 'Jobs', description: 'Jobs category' },
        packages: { value: :packages, text: 'Packages', description: 'Packages category' },
        releases: { value: :releases, text: 'Releases', description: 'Releases category' },
        secure_files: { value: :secure_files, text: 'Secure files', description: 'Secure files category' },
        terraform_state: { value: :terraform_state, text: 'Terraform state', description: 'Terraform state category' }
      }.freeze

      POLICIES = {
        read_containers: { value: :read_containers, type: :read, text: 'Read',
                           description: 'Read container images in a project', category: CATEGORIES[:containers] },
        admin_containers: { value: :admin_containers, type: :admin, text: 'Read and write',
                            description: 'Admin container images in a project', category: CATEGORIES[:containers] },
        read_deployments: { value: :read_deployments, type: :read, text: 'Read',
                            description: 'Read deployments in a project', category: CATEGORIES[:deployments] },
        admin_deployments: { value: :admin_deployments, type: :admin, text: 'Read and write',
                             description: 'Admin deployments in a project', category: CATEGORIES[:deployments] },
        read_environments: { value: :read_environments, type: :read, text: 'Read',
                             description: 'Read environments in a project', category: CATEGORIES[:environments] },
        admin_environments: { value: :admin_environments, type: :admin, text: 'Read and write',
                              description: 'Admin + Stop environments in a project',
                              category: CATEGORIES[:environments] },
        read_jobs: { value: :read_jobs, type: :read, text: 'Read', description: 'Read job metadata and artifacts',
                     category: CATEGORIES[:jobs] },
        admin_jobs: { value: :admin_jobs, type: :admin, text: 'Read and write',
                      description: 'Read job metadata, upload artifacts and update the pipeline status',
                      category: CATEGORIES[:jobs] },
        read_packages: { value: :read_packages, type: :read, text: 'Read', description: 'Read packages',
                         category: CATEGORIES[:packages] },
        admin_packages: { value: :admin_packages, type: :admin, text: 'Read and write', description: 'Admin packages',
                          category: CATEGORIES[:packages] },
        read_releases: { value: :read_releases, type: :read, text: 'Read', description: 'Read releases in a project',
                         category: CATEGORIES[:releases] },
        admin_releases: { value: :admin_releases, type: :admin, text: 'Read and write',
                          description: 'Admin releases in a project', category: CATEGORIES[:releases] },
        read_secure_files: { value: :read_secure_files, type: :read, text: 'Read',
                             description: 'Read secure files in a project', category: CATEGORIES[:secure_files] },
        admin_secure_files: { value: :admin_secure_files, type: :admin, text: 'Read and write',
                              description: 'Admin secure files in a project', category: CATEGORIES[:secure_files] },
        read_terraform_state: { value: :read_terraform_state, type: :read, text: 'Read',
                                description: 'Read terraform state files/version',
                                category: CATEGORIES[:terraform_state] },
        admin_terraform_state: { value: :admin_terraform_state, type: :admin, text: 'Read and write',
                                 description: 'Admin terraform state files/versions',
                                 category: CATEGORIES[:terraform_state] }
      }.freeze
    end
  end
end
