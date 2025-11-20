import { GlFilteredSearchSuggestion, GlFilteredSearchTokenSegment } from '@gitlab/ui';
import { mount } from '@vue/test-utils';
import { nextTick } from 'vue';
import BaseToken from '~/vue_shared/components/filtered_search_bar/tokens/base_token.vue';
import WorkItemTypeToken from '~/vue_shared/components/filtered_search_bar/tokens/work_item_type_token.vue';

const defaultStubs = {
  Portal: true,
  BaseToken,
  GlFilteredSearchSuggestionList: {
    template: '<div></div>',
    methods: {
      getValue: () => '=',
    },
  },
};

const mockWorkItemTypes = [
  { icon: 'issue-type-issue', title: 'Issue', value: 'issue' },
  { icon: 'issue-type-incident', title: 'Incident', value: 'incident' },
  { icon: 'issue-type-task', title: 'Task', value: 'task' },
];

const mockTypeToken = {
  type: 'type',
  title: 'Type',
  icon: 'issue-type-issue',
  token: WorkItemTypeToken,
};

function createComponent(options = {}) {
  const {
    config = mockTypeToken,
    value = { data: '' },
    active = false,
    stubs = defaultStubs,
    listeners = {},
  } = options;
  return mount(WorkItemTypeToken, {
    propsData: {
      config,
      value,
      active,
      cursorPosition: 'start',
    },
    provide: {
      portalName: 'fake target',
      alignSuggestions: function fakeAlignSuggestions() {},
      suggestionsListClass: () => 'custom-class',
      termsAsTokens: () => false,
      hasEpicsFeature: false,
      hasOkrsFeature: false,
      hasQualityManagementFeature: false,
      isGroupIssuesList: false,
      isProject: false,
    },
    stubs,
    listeners,
  });
}

describe('WorkItemTypeToken', () => {
  let wrapper;

  const findBaseToken = () => wrapper.findComponent(BaseToken);
  const findSuggestions = () => wrapper.findAllComponents(GlFilteredSearchSuggestion);
  const findTokenSegments = () => wrapper.findAllComponents(GlFilteredSearchTokenSegment);

  describe('methods', () => {
    describe('getActiveType', () => {
      it('returns type object from types array based on provided data param', () => {
        wrapper = createComponent();

        expect(findBaseToken().props('getActiveTokenValue')(mockWorkItemTypes, 'issue')).toEqual(
          mockWorkItemTypes[0],
        );
      });
    });

    describe('getTypeValue', () => {
      it('returns value property of type object', () => {
        wrapper = createComponent();

        expect(wrapper.vm.getTypeValue(mockWorkItemTypes[0])).toBe('issue');
      });
    });
  });

  describe('template', () => {
    beforeEach(async () => {
      wrapper = createComponent({
        value: { data: 'issue' },
      });

      await nextTick();
    });

    it('renders base-token component', () => {
      const baseTokenEl = findBaseToken();

      expect(baseTokenEl.exists()).toBe(true);
      expect(baseTokenEl.props()).toMatchObject({
        getActiveTokenValue: wrapper.vm.getActiveType,
      });
    });

    it('renders token item when value is selected', () => {
      const tokenSegments = findTokenSegments();

      expect(tokenSegments).toHaveLength(3); // Type, =, "Issue"
      expect(tokenSegments.at(2).text()).toBe('Issue');
    });

    it.each`
      value         | expectedText
      ${'issue'}    | ${'Issue'}
      ${'incident'} | ${'Incident'}
      ${'task'}     | ${'Task'}
    `('when "$value" is selected, shows "$expectedText"', async ({ value, expectedText }) => {
      wrapper = createComponent({
        value: { data: value, operator: '=' },
      });

      await nextTick();

      const tokenSegments = findTokenSegments();
      expect(tokenSegments.at(2).text()).toBe(expectedText);
    });

    describe('when multiple types are selected', () => {
      it('can find and get titles for multiple selected types with "is one of" operator', () => {
        wrapper = createComponent();

        const typesList = wrapper.vm.workItemTypes;
        const selectedTokens = ['issue', 'incident'];

        const foundTypes = selectedTokens.map((token) => typesList.find((t) => t.value === token));

        expect(foundTypes[0]).toEqual(mockWorkItemTypes[0]);
        expect(foundTypes[1]).toEqual(mockWorkItemTypes[1]);
      });

      it('can find and get titles for multiple selected types with "is not one of" operator', () => {
        wrapper = createComponent();

        const typesList = wrapper.vm.workItemTypes;
        const selectedTokens = ['issue', 'task'];

        const foundTypes = selectedTokens.map((token) => typesList.find((t) => t.value === token));

        expect(foundTypes[0]).toEqual(mockWorkItemTypes[0]);
        expect(foundTypes[1]).toEqual(mockWorkItemTypes[2]);
      });
    });

    it('renders suggestions with icons', async () => {
      wrapper = createComponent({
        active: true,
        config: { ...mockTypeToken },
        stubs: { Portal: true },
      });

      await nextTick();

      const suggestions = findSuggestions();

      expect(suggestions.length).toBeGreaterThan(0);
      expect(findBaseToken().props('suggestions')).toEqual(mockWorkItemTypes);
    });

    it('emits listeners in the base-token', () => {
      const mockInput = jest.fn();
      wrapper = createComponent({
        listeners: {
          input: mockInput,
        },
      });

      findBaseToken().vm.$emit('input', [{ data: 'issue', operator: '=' }]);

      expect(mockInput).toHaveBeenLastCalledWith([{ data: 'issue', operator: '=' }]);
    });
  });
});
