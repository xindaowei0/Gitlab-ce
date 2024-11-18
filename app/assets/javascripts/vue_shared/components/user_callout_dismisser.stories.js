import Vue from 'vue';
import VueApollo from 'vue-apollo';
import { withGitLabAPIAccess } from 'storybook_addons/gitlab_api_access';

import UserCalloutDismisser from './user_callout_dismisser.vue';

Vue.use(VueApollo);

export default {
  component: UserCalloutDismisser,
  title: 'vue_shared/components/user_callout_dismisser',
  decorators: [withGitLabAPIAccess],
};

const Template = (args, { argTypes, createVueApollo }) => ({
  components: { UserCalloutDismisser },
  apolloProvider: createVueApollo(),

  props: Object.keys(argTypes),
  template: '<UserCalloutDismisser v-bind="$props" />',
});

export const Default = Template.bind({});
Default.args = {
  featureName: 'security_configuration_devops_alert',
  skipQuery: false,
};
