import { mockMilestone } from 'jest/boards/mock_data';
import IssueMilestone from './issue_milestone.vue';

export default {
  component: IssueMilestone,
  title: 'issuable/IssueMilestone',
};

const Template = (args, { argTypes }) => ({
  components: { IssueMilestone },
  provide: {},
  props: Object.keys(argTypes),
  template: '<issue-milestone v-bind="$props" />',
});

export const Default = Template.bind({});
Default.args = {
  milestone: mockMilestone,
};
