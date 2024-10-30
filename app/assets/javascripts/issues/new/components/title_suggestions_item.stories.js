import mockData from '../../../../../../spec/frontend/issues/new/mock_data';
import TitleSuggestionsItem from './title_suggestions_item.vue';

export default {
  component: TitleSuggestionsItem,
  title: 'issues/new',
};

const Template = (args, { argTypes }) => ({
  components: { TitleSuggestionsItem },
  provide: {},
  props: Object.keys(argTypes),
  template: '<title-suggestions-item v-bind="$props" />',
});

export const Default = Template.bind({});
Default.args = {
  suggestion: {
    ...mockData(),
  },
};
