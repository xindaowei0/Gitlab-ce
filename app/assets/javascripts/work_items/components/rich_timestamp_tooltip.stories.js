import RichTimestampTooltip from './rich_timestamp_tooltip.vue';

export default {
  component: RichTimestampTooltip,
  title: 'work_items/RichTimestampTooltip',
};

const Template = (args, { argTypes }) => ({
  components: { RichTimestampTooltip },
  provide: {},
  props: Object.keys(argTypes),
  template: '<rich-timestamp-tooltip v-bind="$props" />',
});

const currentDate = new Date();
const mockRawTimestamp = currentDate.toISOString();

export const Default = Template.bind({});
Default.args = {
  target: 'some-element',
  rawTimestamp: mockRawTimestamp,
  timestampTypeText: 'Created',
};
