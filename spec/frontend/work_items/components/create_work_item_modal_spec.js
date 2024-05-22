import { nextTick } from 'vue';
import { GlDisclosureDropdownItem, GlModal } from '@gitlab/ui';
import { shallowMount } from '@vue/test-utils';
import createMockApollo from 'helpers/mock_apollo_helper';
import waitForPromises from 'helpers/wait_for_promises';
import CreateWorkItem from '~/work_items/components/create_work_item.vue';
import CreateWorkItemModal from '~/work_items/components/create_work_item_modal.vue';
import groupWorkItemTypesQuery from '~/work_items/graphql/group_work_item_types.query.graphql';
import projectWorkItemTypesQuery from '~/work_items/graphql/project_work_item_types.query.graphql';

const showToast = jest.fn();

describe('CreateWorkItemModal', () => {
  let wrapper;

  const findTrigger = () => wrapper.find('[data-testid="new-epic-button"]');
  const findDropdownItem = () => wrapper.findComponent(GlDisclosureDropdownItem);
  const findModal = () => wrapper.findComponent(GlModal);
  const findForm = () => wrapper.findComponent(CreateWorkItem);

  const workItemTypesQueryHandler = jest.fn().mockResolvedValue({
    data: {
      workspace: {
        id: 'gid://gitlab/Group/24',
        workItemTypes: {
          nodes: [
            {
              id: 'gid://gitlab/WorkItems::Type/8',
              name: 'Epic',
              widgetDefinitions: [
                {
                  type: 'ASSIGNEES',
                  allowsMultipleAssignees: true,
                  canInviteMembers: true,
                  __typename: 'WorkItemWidgetDefinitionAssignees',
                },
                {
                  type: 'DESCRIPTION',
                  __typename: 'WorkItemWidgetDefinitionGeneric',
                },
                {
                  type: 'HIERARCHY',
                  __typename: 'WorkItemWidgetDefinitionHierarchy',
                },
                {
                  type: 'LABELS',
                  allowsScopedLabels: true,
                  __typename: 'WorkItemWidgetDefinitionLabels',
                },
                {
                  type: 'NOTES',
                  __typename: 'WorkItemWidgetDefinitionGeneric',
                },
                {
                  type: 'START_AND_DUE_DATE',
                  __typename: 'WorkItemWidgetDefinitionGeneric',
                },
                {
                  type: 'HEALTH_STATUS',
                  __typename: 'WorkItemWidgetDefinitionGeneric',
                },
                {
                  type: 'STATUS',
                  __typename: 'WorkItemWidgetDefinitionGeneric',
                },
                {
                  type: 'NOTIFICATIONS',
                  __typename: 'WorkItemWidgetDefinitionGeneric',
                },
                {
                  type: 'AWARD_EMOJI',
                  __typename: 'WorkItemWidgetDefinitionGeneric',
                },
                {
                  type: 'LINKED_ITEMS',
                  __typename: 'WorkItemWidgetDefinitionGeneric',
                },
                {
                  type: 'CURRENT_USER_TODOS',
                  __typename: 'WorkItemWidgetDefinitionGeneric',
                },
                {
                  type: 'COLOR',
                  __typename: 'WorkItemWidgetDefinitionGeneric',
                },
                {
                  type: 'ROLLEDUP_DATES',
                  __typename: 'WorkItemWidgetDefinitionGeneric',
                },
                {
                  type: 'PARTICIPANTS',
                  __typename: 'WorkItemWidgetDefinitionGeneric',
                },
                {
                  type: 'TIME_TRACKING',
                  __typename: 'WorkItemWidgetDefinitionGeneric',
                },
              ],
              __typename: 'WorkItemType',
            },
          ],
          __typename: 'WorkItemTypeConnection',
        },
        __typename: 'Group',
      },
    },
  });

  const groupWorkItemTypesQueryHandler = jest.fn().mockResolvedValue({
    data: {
      workspace: {
        id: 'gid://gitlab/Group/24',
        workItemTypes: {
          nodes: [
            {
              id: 'gid://gitlab/WorkItems::Type/8',
              name: 'Epic',
              widgetDefinitions: [
                {
                  type: 'ASSIGNEES',
                  allowsMultipleAssignees: true,
                  canInviteMembers: true,
                  __typename: 'WorkItemWidgetDefinitionAssignees',
                },
                {
                  type: 'DESCRIPTION',
                  __typename: 'WorkItemWidgetDefinitionGeneric',
                },
                {
                  type: 'HIERARCHY',
                  __typename: 'WorkItemWidgetDefinitionHierarchy',
                },
                {
                  type: 'LABELS',
                  allowsScopedLabels: true,
                  __typename: 'WorkItemWidgetDefinitionLabels',
                },
                {
                  type: 'NOTES',
                  __typename: 'WorkItemWidgetDefinitionGeneric',
                },
                {
                  type: 'START_AND_DUE_DATE',
                  __typename: 'WorkItemWidgetDefinitionGeneric',
                },
                {
                  type: 'HEALTH_STATUS',
                  __typename: 'WorkItemWidgetDefinitionGeneric',
                },
                {
                  type: 'STATUS',
                  __typename: 'WorkItemWidgetDefinitionGeneric',
                },
                {
                  type: 'NOTIFICATIONS',
                  __typename: 'WorkItemWidgetDefinitionGeneric',
                },
                {
                  type: 'AWARD_EMOJI',
                  __typename: 'WorkItemWidgetDefinitionGeneric',
                },
                {
                  type: 'LINKED_ITEMS',
                  __typename: 'WorkItemWidgetDefinitionGeneric',
                },
                {
                  type: 'CURRENT_USER_TODOS',
                  __typename: 'WorkItemWidgetDefinitionGeneric',
                },
                {
                  type: 'COLOR',
                  __typename: 'WorkItemWidgetDefinitionGeneric',
                },
                {
                  type: 'ROLLEDUP_DATES',
                  __typename: 'WorkItemWidgetDefinitionGeneric',
                },
                {
                  type: 'PARTICIPANTS',
                  __typename: 'WorkItemWidgetDefinitionGeneric',
                },
                {
                  type: 'TIME_TRACKING',
                  __typename: 'WorkItemWidgetDefinitionGeneric',
                },
              ],
              __typename: 'WorkItemType',
            },
          ],
          __typename: 'WorkItemTypeConnection',
        },
        __typename: 'Group',
      },
    },
  });

  const createComponent = (propsData = { workItemTypeName: 'issue' }) => {
    const apolloProvider = createMockApollo([
      [projectWorkItemTypesQuery, workItemTypesQueryHandler],
      [groupWorkItemTypesQuery, groupWorkItemTypesQueryHandler],
    ]);

    wrapper = shallowMount(CreateWorkItemModal, {
      propsData,
      apolloProvider,
      provide: {
        fullPath: 'full-path',
        isGroup: false,
      },
      mocks: {
        $toast: {
          show: showToast,
        },
      },
    });
  };

  it('passes workItemTypeName to CreateWorkItem', () => {
    createComponent();

    expect(findForm().props('workItemTypeName')).toBe('issue');
  });

  it('shows toast on workItemCreated', async () => {
    createComponent();

    await waitForPromises();
    findForm().vm.$emit('workItemCreated', { webUrl: '/' });

    expect(showToast).toHaveBeenCalledWith('Issue created', expect.any(Object));
  });

  describe('default trigger', () => {
    it('opens modal on trigger click', async () => {
      createComponent();

      await waitForPromises();

      findTrigger().vm.$emit('click');

      await nextTick();

      expect(findModal().props('visible')).toBe(true);
    });
  });

  describe('dropdown item trigger', () => {
    it('renders a dropdown item component', () => {
      createComponent({ asDropdownItem: true });

      expect(findDropdownItem().exists()).toBe(true);
    });
  });

  it('closes modal on cancel event from form', async () => {
    createComponent();

    await waitForPromises();

    await nextTick();

    findForm().vm.$emit('cancel');

    expect(findModal().props('visible')).toBe(false);
  });
});
