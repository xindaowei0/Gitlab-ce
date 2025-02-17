import { s__ } from '~/locale';

export const OPTIONS = {
  blank: {
    key: 'blank',
    value: 'blank_project',
    component: () => import('./components/blank_project_form.vue'),
    selector: '#blank-project-pane',
    title: s__('ProjectsNew|Create blank project'),
    description: s__(
      'ProjectsNew|Create a blank project to store your files, plan your work, and collaborate on code, among other things.',
    ),
  },
  template: {
    key: 'template',
    value: 'create_from_template',
    component: () => import('./components/template_project_form.vue'),
    selector: '#create-from-template-pane',
    title: s__('ProjectsNew|Create from template'),
    description: s__(
      'ProjectsNew|Create a project pre-populated with the necessary files to get you started quickly.',
    ),
  },
  ci: {
    key: 'ci',
    value: 'cicd_for_external_repo',
    component: () => import('./components/ci_cd_project_form.vue'),
    selector: '#ci-cd-project-pane',
    title: s__('ProjectsNew|Run CI/CD for external repository'),
    description: s__('ProjectsNew|Connect your external repository to GitLab CI/CD.'),
  },
  import: {
    key: 'import',
    value: 'import_project',
    component: () => import('./components/import_project_form.vue'),
    selector: '#import-project-pane',
    title: s__('ProjectsNew|Import project'),
    description: s__(
      'ProjectsNew|Migrate your data from an external source like GitHub, Bitbucket, or another instance of GitLab.',
    ),
    icons: ['tanuki', 'github', 'bitbucket', 'gitea'],
    disabledMessage: s__(
      'ProjectsNew|Contact an administrator to enable options for importing your project',
    ),
  },
  transfer: {
    key: 'transfer',
    value: 'transfer_project',
    selector: '#transfer-project-pane',
    title: s__('ProjectsNew|Direct transfer projects with a top-level Group'),
    description: s__('ProjectsNew|Migrate your data from another GitLab instance.'),
    disabled: true,
    disabledMessage: s__('ProjectsNew|Available only for projects within groups'),
  },
};

export const K8S_OPTION = {
  value: 'kubernetes',
  text: s__('DeploymentTarget|Kubernetes (GKE, EKS, OpenShift, and so on)'),
};

export const DEPLOYMENT_TARGET_SELECTIONS = [
  K8S_OPTION,
  {
    value: 'managed_container_runtime',
    text: s__('DeploymentTarget|Managed container runtime (Fargate, Cloud Run, DigitalOcean App)'),
  },
  {
    value: 'self_managed_container_runtime',
    text: s__(
      'DeploymentTarget|Self-managed container runtime (Podman, Docker Swarm, Docker Compose)',
    ),
  },
  {
    value: 'heroku',
    text: s__('DeploymentTarget|Heroku'),
  },
  {
    value: 'virtual_machine',
    text: s__('DeploymentTarget|Virtual machine (for example, EC2)'),
  },
  {
    value: 'mobile_app_store',
    text: s__('DeploymentTarget|Mobile app store'),
  },
  {
    value: 'registry',
    text: s__('DeploymentTarget|Registry (package or container)'),
  },
  {
    value: 'infrastructure_provider',
    text: s__('DeploymentTarget|Infrastructure provider (Terraform, Cloudformation, and so on)'),
  },
  {
    value: 'serverless_backend',
    text: s__('DeploymentTarget|Serverless backend (Lambda, Cloud functions)'),
  },
  {
    value: 'edge_computing',
    text: s__('DeploymentTarget|Edge Computing (e.g. Cloudflare Workers)'),
  },
  {
    value: 'web_deployment_platform',
    text: s__('DeploymentTarget|Web Deployment Platform (Netlify, Vercel, Gatsby)'),
  },
  {
    value: 'gitlab_pages',
    text: s__('DeploymentTarget|GitLab Pages'),
  },
  {
    value: 'other_hosting_service',
    text: s__('DeploymentTarget|Other hosting service'),
  },
  {
    value: 'no_deployment',
    text: s__('DeploymentTarget|No deployment planned'),
  },
];
