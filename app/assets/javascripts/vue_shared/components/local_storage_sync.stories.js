import LocalStorageSync from './local_storage_sync.vue';

export default {
  component: LocalStorageSync,
  title: 'vue_shared/components/local_storage_sync',
};

const Template = (args, { argTypes }) => ({
  components: { LocalStorageSync },

  props: Object.keys(argTypes),
  template: '<LocalStorageSync v-bind="$props" />',
});

export const Default = Template.bind({});
Default.args = {
  storageKey: 'mr_activity_filters_2',
  value: [
    'approval',
    'assignees_reviewers',
    'bot_comments',
    'comments',
    'commit_branches',
    'edits',
    'labels',
    'lock_status',
    'mentions',
    'status',
    'tracking',
  ],
  asString: false,
  persist: true,
  clear: false,
};
