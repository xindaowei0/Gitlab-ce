import AlertSummaryRow from '~/vue_shared/alert_details/components/alert_summary_row.vue';

export default {
  component: AlertSummaryRow,
  title: 'vue_shared/alert_details/alert_summary_row',
};

const Template = (args, { argTypes }) => ({
  components: { AlertSummaryRow },
  props: Object.keys(argTypes),
  template: '<alert-summary-row v-bind="$props" />',
});

export const Default = Template.bind({});
Default.args = {
  label: 'Alert Summary Row Label',
};
