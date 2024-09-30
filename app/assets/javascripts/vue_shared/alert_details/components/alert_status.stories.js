import { PAGE_CONFIG } from '~/vue_shared/alert_details/constants';
import AlertStatus from '~/vue_shared/alert_details/components/alert_status.vue';
import mockAlerts from '../../../../../../spec/frontend/vue_shared/alert_details/mocks/alerts.json';

export default {
  component: AlertStatus,
  title: 'vue_shared/alert_details/components/alert_status',
};

const Template = (args, { argTypes }) => ({
  components: { AlertStatus },
  props: Object.keys(argTypes),
  template: '<alert-status v-bind="$props" />',
});

export const Default = Template.bind({});
Default.args = {
  projectPath: 'gitlab-org/gitlab-test',
  alert: mockAlerts[0],
  isSidebar: false,
  statuses: PAGE_CONFIG.OPERATIONS.STATUSES,
};
