import CodeDropdownDownloadItem from './code_dropdown_download_item.vue';

export default {
  component: CodeDropdownDownloadItem,
  title: 'vue_shared/components/code_dropdown/code_dropdown_download_item',
};

const Template = (args, { argTypes }) => ({
  components: { CodeDropdownDownloadItem },
  props: Object.keys(argTypes),
  template: '<CodeDropdownDownloadItem v-bind="$props" />',
});

export const Default = Template.bind({});
Default.args = {
  items: [
    {
      text: 'zip',
      href: '/qa-sandbox-562a63b00e52/qa-test-2024-11-12-14-26-03-0ba21e9be21b0f92/project-with-code-9d53f643766c6edc/-/archive/main/project-with-code-9d53f643766c6edc-main.zip',
    },
    {
      text: 'tar.gz',
      href: '/qa-sandbox-562a63b00e52/qa-test-2024-11-12-14-26-03-0ba21e9be21b0f92/project-with-code-9d53f643766c6edc/-/archive/main/project-with-code-9d53f643766c6edc-main.tar.gz',
    },
    {
      text: 'tar.bz2',
      href: '/qa-sandbox-562a63b00e52/qa-test-2024-11-12-14-26-03-0ba21e9be21b0f92/project-with-code-9d53f643766c6edc/-/archive/main/project-with-code-9d53f643766c6edc-main.tar.bz2',
    },
    {
      text: 'tar',
      href: '/qa-sandbox-562a63b00e52/qa-test-2024-11-12-14-26-03-0ba21e9be21b0f92/project-with-code-9d53f643766c6edc/-/archive/main/project-with-code-9d53f643766c6edc-main.tar',
    },
  ],
};
