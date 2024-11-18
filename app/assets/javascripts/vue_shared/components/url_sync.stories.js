import UrlSync from './url_sync.vue';

export default {
  component: UrlSync,
  title: 'vue_shared/components/url_sync',
};

const Template = (args, { argTypes }) => ({
  components: { UrlSync },

  props: Object.keys(argTypes),
  template: '<UrlSync v-bind="$props" />',
});

export const Default = Template.bind({});
Default.args = {
  query: {
    start_date: '2023-11-19',
    end_date: '2024-11-18',
  },
  urlParamsUpdateStrategy: 'merge',
  historyUpdateMethod: 'push',
};
