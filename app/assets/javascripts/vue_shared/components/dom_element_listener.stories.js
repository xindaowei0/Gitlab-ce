import DomElementListener from './dom_element_listener.vue';

export default {
  component: DomElementListener,
  title: 'vue_shared/components/dom_element_listener',
};

const Template = (args, { argTypes }) => ({
  components: { DomElementListener },

  props: Object.keys(argTypes),
  template: '<DomElementListener v-bind="$props" />',
});

export const Default = Template.bind({});
Default.args = {
  selector: '#js-open-mobile-filters',
};
