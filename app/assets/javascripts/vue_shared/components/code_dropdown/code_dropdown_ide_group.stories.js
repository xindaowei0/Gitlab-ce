import CodeDropdownIdeGroup from './code_dropdown_ide_group.vue';

export default {
  component: CodeDropdownIdeGroup,
  title: 'vue_shared/components/code_dropdown/code_dropdown_ide_group',
};

const Template = (args, { argTypes }) => ({
  components: { CodeDropdownIdeGroup },
  props: Object.keys(argTypes),
  template: '<CodeDropdownIdeGroup v-bind="$props" />',
});

export const Default = Template.bind({});
Default.args = {
  items: [
    {
      type: 'button-group',
      text: 'Visual Studio Code',
      items: [
        {
          text: 'SSH',
          href: 'vscode://vscode.git/clone?url=ssh%3A%2F%2Fgit%40gdk.test%3A2222%2Ftoolbox%2Fgitlab-smoke-tests.git',
        },
        {
          text: 'HTTPS',
          href: 'vscode://vscode.git/clone?url=http%3A%2F%2Fgdk.test%3A3000%2Ftoolbox%2Fgitlab-smoke-tests.git',
        },
      ],
    },
    {
      type: 'button',
      text: 'XCode',
      href: 'http://link-for-xcode.com',
    },
  ],
};
