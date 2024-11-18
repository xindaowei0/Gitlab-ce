import Vue from 'vue';
import VueApollo from 'vue-apollo';
import { withGitLabAPIAccess } from 'storybook_addons/gitlab_api_access';

import UserSelect from './user_select.vue';

Vue.use(VueApollo);

export default {
  component: UserSelect,
  title: 'vue_shared/components/user_select/user_select',
  decorators: [withGitLabAPIAccess],
};

const Template = (args, { argTypes, createVueApollo }) => ({
  components: { UserSelect },
  apolloProvider: createVueApollo(),
  provide: {
    projectPath: 'projectPath',
  },
  props: Object.keys(argTypes),
  template: '<UserSelect v-bind="$props" />',
});

export const Default = Template.bind({});
Default.args = {
  headerText: 'Select assignees',
  text: 'Assignees',
  fullPath:
    'qa-sandbox-35855de66959/qa-test-2024-11-18-18-09-04-eb92f269add98a52/project-with-merge-request-11646305a8b6e4e4',
  iid: '1',
  value: [],
  allowMultipleAssignees: true,
  currentUser: {
    username: 'root',
    name: 'Administrator',
    avatarUrl:
      'https://www.gravatar.com/avatar/7a587c72484174192edf9851024cc4f9c3e966ff0ce6e01b96a26e0791a68452?s=80&d=identicon',
    canMerge: true,
  },
  issuableType: 'merge_request',
  isEditing: false,
  issuableId: 159,
  issuableAuthor: {
    __typename: 'MergeRequestAuthor',
    mergeRequestInteraction: {
      __typename: 'UserMergeRequestInteraction',
      canMerge: true,
    },
    id: 'gid://gitlab/User/1',
    avatarUrl:
      'https://www.gravatar.com/avatar/7a587c72484174192edf9851024cc4f9c3e966ff0ce6e01b96a26e0791a68452?s=80&d=identicon',
    name: 'Administrator',
    username: 'root',
    webUrl: 'http://127.0.0.1:3000/root',
    webPath: '/root',
    status: null,
  },
};
