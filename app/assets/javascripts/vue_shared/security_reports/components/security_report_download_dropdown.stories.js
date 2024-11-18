import SecurityReportDownloadDropdown from './security_report_download_dropdown.vue';

export default {
  component: SecurityReportDownloadDropdown,
  title: 'vue_shared/security_reports/components/security_report_download_dropdown',
};

const Template = (args, { argTypes }) => ({
  components: { SecurityReportDownloadDropdown },

  props: Object.keys(argTypes),
  template: '<SecurityReportDownloadDropdown v-bind="$props" />',
});

export const Default = Template.bind({});
Default.args = {};
