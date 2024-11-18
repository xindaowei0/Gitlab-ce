import Vue from 'vue';
import VueApollo from 'vue-apollo';
import { withGitLabAPIAccess } from 'storybook_addons/gitlab_api_access';

import ConfirmForkModal from './confirm_fork_modal.vue';

Vue.use(VueApollo);

export default {
  component: ConfirmForkModal,
  title: 'vue_shared/components/web_ide/confirm_fork_modal',
  decorators: [withGitLabAPIAccess],
};

const Template = (args, { argTypes, createVueApollo }) => ({
  components: { ConfirmForkModal },
  apolloProvider: createVueApollo(),

  props: Object.keys(argTypes),
  template: '<ConfirmForkModal v-bind="$props" />',
});

export const Default = Template.bind({});
Default.args = {
  visible: false,
  modalId: 'modal-confirm-fork-webide',
  forkPath:
    '/qa-sandbox-07969a4a5f56/qa-test-2024-11-18-18-33-01-995dd837b637cefb/default-mr-template-project-81ab45cc847ad966/-/forks/new',
};
