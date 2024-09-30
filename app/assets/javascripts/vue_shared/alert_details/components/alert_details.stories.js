import Vue from 'vue';
import VueApollo from 'vue-apollo';
import { withGitLabAPIAccess } from 'storybook_addons/gitlab_api_access';
import AlertDetails from '~/vue_shared/alert_details/components/alert_details.vue';
import { SEVERITY_LEVELS } from '~/vue_shared/alert_details/constants';
import mockAlerts from '../../../../../../spec/frontend/vue_shared/alert_details/mocks/alerts.json';

Vue.use(VueApollo);

export default {
  component: AlertDetails,
  title: 'vue_shared/alert_details/alert_details',
  decorators: [withGitLabAPIAccess],
};

const Template = (args, { argTypes, createVueApollo }) => ({
  components: { AlertDetails },
  apolloProvider: createVueApollo(),
  props: Object.keys(argTypes),
  template: '<alert-details v-bind="$props" />',
});

export const Default = Template.bind({});
Default.args = {
  alertId: '1',
  projectPath: 'root/alerts',
  projectIssuesPath: 'root/alerts/-/issues',
  projectId: '1',
  alert: mockAlerts[0],
  statuses: ['active', 'inactive'],
  severityLabels: SEVERITY_LEVELS,
};
