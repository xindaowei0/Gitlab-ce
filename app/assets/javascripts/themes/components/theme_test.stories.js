import ThemeTest from './theme_test.vue';

export default {
  component: ThemeTest,
  title: 'themes/theme_test',
};

const Template = () => ({
  components: { ThemeTest },
  template: `
    <div>
      <theme-test theme="ui-indigo" />
      <theme-test theme="ui-light-indigo" />
      <theme-test theme="ui-blue" />
      <theme-test theme="ui-light-blue" />
      <theme-test theme="ui-green" />
      <theme-test theme="ui-light-green" />
      <theme-test theme="ui-red" />
      <theme-test theme="ui-light-red" />
      <theme-test theme="ui-gray" />
      <theme-test theme="ui-neutral" />
    </div>
  `,
});

export const Default = Template.bind({});
