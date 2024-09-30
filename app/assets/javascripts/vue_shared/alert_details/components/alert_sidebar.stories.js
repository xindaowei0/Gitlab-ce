import mockAlerts from '../../../../../../spec/frontend/vue_shared/alert_details/mocks/alerts.json';
import AlertSidebar from './alert_sidebar.vue';

export default {
  component: AlertSidebar,
  title: 'vue_shared/alert_details/alert_sidebar',
};

const Template = (args, { argTypes }) => ({
  components: { AlertSidebar },
  props: Object.keys(argTypes),
  template: '<alert-sidebar v-bind="$props" />',
  provide: {
    projectPath: 'projectPath',
    projectId: '1',
  },
});

export const Default = Template.bind({});
Default.args = {
  alert: mockAlerts[0],
};
