import Vue from 'vue';
import VueApollo from 'vue-apollo';
import { withGitLabAPIAccess } from 'storybook_addons/gitlab_api_access';

import ManageViaMr from './manage_via_mr.vue';

Vue.use(VueApollo);

export default {
  component: ManageViaMr,
  title: 'vue_shared/security_configuration/components/manage_via_mr',
  decorators: [withGitLabAPIAccess],
};

const Template = (args, { argTypes, createVueApollo }) => ({
  components: { ManageViaMr },
  apolloProvider: createVueApollo(),
  provide: {
    projectFullPath: 'projectFullPath',
  },
  props: Object.keys(argTypes),
  template: '<ManageViaMr v-bind="$props" />',
});

export const Default = Template.bind({});
Default.args = {
  feature: {
    type: 'secret_detection',
    configured: false,
    configurationPath: null,
    available: true,
    canEnableByMergeRequest: true,
    metaInfoPath: null,
    onDemandAvailable: false,
    securityFeatures: {
      name: 'Pipeline Secret Detection',
      description: 'Analyze your source code and Git history for secrets by using CI/CD pipelines.',
      helpPath: '/help/user/application_security/secret_detection/pipeline/index.md',
      configurationHelpPath:
        '/help/user/application_security/secret_detection/pipeline/index.md#configuration',
      type: 'secret_detection',
    },
    name: 'Pipeline Secret Detection',
    description: 'Analyze your source code and Git history for secrets by using CI/CD pipelines.',
    helpPath: '/help/user/application_security/secret_detection/pipeline/index.md',
    configurationHelpPath:
      '/help/user/application_security/secret_detection/pipeline/index.md#configuration',
  },
  variant: 'confirm',
  category: 'secondary',
};
