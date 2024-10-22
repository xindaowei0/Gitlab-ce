import { createMockMergeRequest } from '../../../../../spec/frontend/merge_request_dashboard/mock_data';
import MergeRequest from './merge_request.vue';

const mockMergeRequest = createMockMergeRequest();

const Template = (_, { argTypes }) => {
  return {
    components: { MergeRequest },
    props: Object.keys(argTypes),
    template: '<merge-request v-bind="$props" />',
  };
};

export default {
  component: MergeRequest,
  title: 'merge_requests_dashboard/merge_request',
};

export const Default = Template.bind({});
Default.args = {
  mergeRequest: mockMergeRequest,
};

export const WithApprovalNeeded = Template.bind({});
WithApprovalNeeded.args = {
  mergeRequest: {
    ...mockMergeRequest,
    approved: false,
    approvalsRequired: 4,
    approvalsLeft: 2,
    approvedBy: {
      nodes: [
        {
          id: 1,
        },
        {
          id: 2,
        },
      ],
    },
  },
};
