import { GlForm } from '@gitlab/ui';
import { shallowMount } from '@vue/test-utils';
import MockAdapter from 'axios-mock-adapter';
import { nextTick } from 'vue';
import waitForPromises from 'helpers/wait_for_promises';
import axios from '~/lib/utils/axios_utils';
import WorkItemBulkEditLabels from '~/work_items/components/work_item_bulk_edit/work_item_bulk_edit_labels.vue';
import WorkItemBulkEditSidebar from '~/work_items/components/work_item_bulk_edit/work_item_bulk_edit_sidebar.vue';
import WorkItemBulkEditState from '~/work_items/components/work_item_bulk_edit/work_item_bulk_edit_state.vue';

describe('WorkItemBulkEditSidebar component', () => {
  let axiosMock;
  let wrapper;

  const checkedItems = [
    { id: 'gid://gitlab/WorkItem/11', title: 'Work Item 11' },
    { id: 'gid://gitlab/WorkItem/22', title: 'Work Item 22' },
  ];

  const createComponent = (props = {}) => {
    wrapper = shallowMount(WorkItemBulkEditSidebar, {
      propsData: {
        checkedItems,
        fullPath: 'group/project',
        isGroup: false,
        ...props,
      },
    });
  };

  const findForm = () => wrapper.findComponent(GlForm);
  const findStateComponent = () => wrapper.findComponent(WorkItemBulkEditState);
  const findAddLabelsComponent = () => wrapper.findAllComponents(WorkItemBulkEditLabels).at(0);
  const findRemoveLabelsComponent = () => wrapper.findAllComponents(WorkItemBulkEditLabels).at(1);

  beforeEach(() => {
    axiosMock = new MockAdapter(axios);
  });

  afterEach(() => {
    axiosMock.restore();
  });

  describe('form', () => {
    it('renders', () => {
      createComponent();

      expect(findForm().attributes('id')).toBe('work-item-list-bulk-edit');
    });

    describe('when epics list', () => {
      it('emits "bulk-edit" event when submitted', () => {
        createComponent({ isEpicsList: true });

        const addLabelIds = ['gid://gitlab/Label/1'];
        const removeLabelIds = ['gid://gitlab/Label/2'];

        findAddLabelsComponent().vm.$emit('select', addLabelIds);
        findRemoveLabelsComponent().vm.$emit('select', removeLabelIds);
        findForm().vm.$emit('submit', { preventDefault: () => {} });

        expect(wrapper.emitted('bulk-edit')).toEqual([
          [
            {
              ids: checkedItems.map((item) => item.id),
              addLabelIds,
              removeLabelIds,
            },
          ],
        ]);
        expect(findAddLabelsComponent().props('selectedLabelsIds')).toEqual([]);
        expect(findRemoveLabelsComponent().props('selectedLabelsIds')).toEqual([]);
      });
    });

    describe('when not epics list', () => {
      it('emits "bulk-edit" event when submitted', async () => {
        createComponent();

        const addLabelIds = ['gid://gitlab/Label/1'];
        const removeLabelIds = ['gid://gitlab/Label/2'];

        findStateComponent().vm.$emit('select', 'reopen');
        findAddLabelsComponent().vm.$emit('select', addLabelIds);
        findRemoveLabelsComponent().vm.$emit('select', removeLabelIds);
        findForm().vm.$emit('submit', { preventDefault: () => {} });
        await waitForPromises();

        expect(axiosMock.history.post[0].url).toBe('/group/project/-/issues/bulk_update');
        expect(axiosMock.history.post[0].data).toBe(
          JSON.stringify({
            update: {
              add_label_ids: [1],
              issuable_ids: '11,22',
              remove_label_ids: [2],
              state_event: 'reopen',
            },
          }),
        );
      });
    });
  });

  describe('"State" component', () => {
    it.each([true, false])('renders depending on isEpicsList prop', (isEpicsList) => {
      createComponent({ isEpicsList });

      expect(findStateComponent().exists()).toBe(!isEpicsList);
    });
  });

  describe('"Add labels" component', () => {
    beforeEach(() => {
      createComponent();
    });

    it('renders', () => {
      expect(findAddLabelsComponent().props('formLabel')).toBe('Add labels');
    });

    it('updates labels to add when "Add labels" component emits "select" event', async () => {
      const labelIds = ['gid://gitlab/Label/1', 'gid://gitlab/Label/2'];

      findAddLabelsComponent().vm.$emit('select', labelIds);
      await nextTick();

      expect(findAddLabelsComponent().props('selectedLabelsIds')).toEqual(labelIds);
    });
  });

  describe('"Remove labels" component', () => {
    beforeEach(() => {
      createComponent();
    });

    it('renders', () => {
      expect(findRemoveLabelsComponent().props('formLabel')).toBe('Remove labels');
    });

    it('updates labels to remove when "Remove labels" component emits "select" event', async () => {
      const labelIds = ['gid://gitlab/Label/1', 'gid://gitlab/Label/2'];

      findRemoveLabelsComponent().vm.$emit('select', labelIds);
      await nextTick();

      expect(findRemoveLabelsComponent().props('selectedLabelsIds')).toEqual(labelIds);
    });
  });
});
