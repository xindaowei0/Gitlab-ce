import WidgetComponent from './widget_component.vue';

export default {
  component: WidgetComponent,
  title: 'vue_shared/widget',
};

const Template = (args, { argTypes }) => ({
  components: { WidgetComponent },
  props: Object.keys(argTypes),
  template: `
    <widget-component v-bind="$props" ref="widgetComponent">
      <template v-if="customActions" #actions>
        <code>#actions</code> slot
      </template>

      <template v-if="descriptionEnabled" #description>
        <code>#description</code> slot
      </template>

      <template #form>
        <p>Widget add form</p>
        <div class="gl-flex gl-gap-3">
          <gl-button variant="confirm">Add item</gl-button>
          <gl-button @click="$refs.widgetComponent.hideForm">Cancel</gl-button>
        </div>
      </template>

      <template v-if="empty" #empty>
        {{ empty }}
      </template>
      <template v-else>
        <code>#default</code> slot
      </template>
    </widget-component>
  `,
});

const defaultArgs = {
  descriptionEnabled: false,
  customActions: false,
};

export const Default = Template.bind({});
Default.args = {
  ...defaultArgs,
  title: 'Widget title',
  icon: 'issues',
  count: 99,
  toggleText: 'Add',
  isCollapsible: true,
};

export const Empty = Template.bind({});
Empty.args = {
  ...defaultArgs,
  title: 'Widget title',
  description: 'Description text',
  icon: 'issues',
  count: 99,
  toggleText: 'Add',
  empty: 'Empty state message.',
  isCollapsible: true,
};

export const WithDescription = Template.bind({});
WithDescription.args = {
  ...defaultArgs,
  title: 'Widget title',
  description: 'Description text',
  icon: 'issues',
  count: 99,
  toggleText: 'Add',
  descriptionEnabled: true,
};

export const WithCustomActions = Template.bind({});
WithCustomActions.args = {
  ...defaultArgs,
  title: 'Widget title',
  icon: 'issues',
  count: 99,
  toggleText: 'Add',
  customActions: true,
  isCollapsible: true,
};
