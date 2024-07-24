import { GlPagination } from '@gitlab/ui';

import CrudComponent from '~/vue_shared/components/crud_component.vue';
import BroadcastMessagesBase from '~/admin/broadcast_messages/components/base.vue';
import { generateMockMessages } from '../../../../../spec/frontend/admin/broadcast_messages/mock_data';

export default {
  title: 'admin/broadcast_messages/base', // Adjust the path as needed
  component: BroadcastMessagesBase,
};

const Template = (args, { argTypes }) => ({
  props: Object.keys(argTypes),
  components: { BroadcastMessagesBase, GlPagination, CrudComponent },
  template: '<BroadcastMessagesBase v-bind="$props" />',
});

export const Default = Template.bind({});
Default.args = {
  page: 1,
  messagesCount: 5,
  messages: generateMockMessages(5),
};

export const Empty = Template.bind({});
Empty.args = {
  page: 1,
  messagesCount: 0,
  messages: [],
};

export const Loading = Template.bind({});
Loading.args = {
  page: 1,
  messagesCount: 0,
  messages: [],
};
Loading.loaders = [
  async () => {
    await new Promise((resolve) => {
      setTimeout(resolve, 1000);
    });

    return {
      messagesCount: 5,
      messages: generateMockMessages(5),
    };
  },
];

export const Error = Template.bind({});
Error.args = {
  page: 1,
  messagesCount: 0,
  messages: [],
};
Error.decorators = [
  () => ({
    template: `<div><story /><div class="gl-alert gl-alert-danger">${BroadcastMessagesBase.i18n.deleteError}</div></div>`,
  }),
];
