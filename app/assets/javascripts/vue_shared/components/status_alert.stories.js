import StatusAlert from './status_alert.vue';

export default {
  component: StatusAlert,
  title: 'vue_shared/status_alert',
};

const defaultArgs = {
  messages: ['The item could not be created.'],
};

const Template = (args, { argTypes }) => ({
  components: { StatusAlert },
  props: Object.keys(argTypes),
  template: `<status-alert v-bind="$props" />`,
});

const SlotTemplate = (args, { argTypes }) => ({
  components: { StatusAlert },
  props: Object.keys(argTypes),
  template: `
    <status-alert v-bind="$props">
      ${args.slotContent || ''}
    </status-alert>
  `,
});

export const Default = Template.bind({});
Default.args = {
  ...defaultArgs,
};

export const ErrorsList = Template.bind({});
ErrorsList.args = {
  ...defaultArgs,
  messages: ['The item could not be created.', 'The item could not be updated.'],
};

export const WithTitle = Template.bind({});
WithTitle.args = {
  ...defaultArgs,
  variant: 'success',
  title: 'Item created successfully',
  messages: ['All is well', "A little more and we're there"],
};

export const WithCustomSlotContent = SlotTemplate.bind({});
WithCustomSlotContent.args = {
  title: 'Custom Content Alert',
  variant: 'info',
  slotContent: `
    <div>
      <strong>This is custom content</strong>
      <p>You can add any HTML content here through the slot <a href='#'>including links</a>.</p>
    </div>
  `,
};
