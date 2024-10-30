import { workItemObjectiveMetadataWidgets } from '../../../../../../spec/frontend/work_items/mock_data';
import WorkItemLinkChildMetadata from './work_item_link_child_metadata.vue';

export default {
  component: WorkItemLinkChildMetadata,
  title: 'work_items/shared/WorkItemLinkChildMetadata',
};

const Template = (args, { argTypes }) => ({
  components: { WorkItemLinkChildMetadata },
  provide: {},
  props: Object.keys(argTypes),
  template: '<work-item-link-child-metadata v-bind="$props" />',
});

export const Default = Template.bind({});
Default.args = {
  iid: '1',
  reference: 'test-project-path#1',
  metadataWidgets: workItemObjectiveMetadataWidgets,
};
