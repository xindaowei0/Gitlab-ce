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
  storageKey: 'sort_direction_merge_request',
  value: 'asc',
  asString: true,
  persist: true,
  clear: false,
};
