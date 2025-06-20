import { GlTable } from '@gitlab/ui';
import { mountExtended } from 'helpers/vue_test_utils_helper';
import CrudComponent from '~/vue_shared/components/crud_component.vue';
import ExclusionSettings from '~/pages/projects/shared/permissions/components/exclusion_settings.vue';
import { createAlert } from '~/alert';

jest.mock('~/alert');

const defaultProps = {
  exclusionRules: ['*.log', 'node_modules/', 'secrets.json'],
};

describe('ExclusionSettings', () => {
  let wrapper;

  const mountComponent = (props = {}, mountFn = mountExtended) => {
    const propsData = {
      ...defaultProps,
      ...props,
    };

    return mountFn(ExclusionSettings, {
      propsData,
    });
  };

  const findCrudComponent = () =>
    wrapper.findByTestId('exclusion-settings-crud').findComponent(CrudComponent);
  const findTable = () => wrapper.findByTestId('exclusion-rules-table').findComponent(GlTable);
  const findAddForm = () => wrapper.findByTestId('exclusion-add-form');
  const findAddButton = () => wrapper.findByTestId('add-exclusion-rule-button');
  const findCancelButton = () => wrapper.findByTestId('cancel-exclusion-rule-button');
  const findPatternInput = () => wrapper.findByTestId('exclusion-pattern-input');
  const findDeleteButtons = () => wrapper.findAllByTestId('delete-exclusion-rule');

  beforeEach(() => {
    wrapper = mountComponent();
    // Mock the modal ref
    wrapper.vm.$refs.deleteModal = { show: jest.fn() };
  });

  afterEach(() => {
    jest.clearAllMocks();
  });

  describe('rendering', () => {
    it('renders the CRUD component with correct props', () => {
      const crudComponent = findCrudComponent();

      expect(crudComponent.exists()).toBe(true);
      expect(crudComponent.props()).toMatchObject({
        title: wrapper.vm.$options.i18n.title,
        description: wrapper.vm.$options.i18n.description,
        count: 3,
        icon: 'remove',
        toggleText: wrapper.vm.$options.i18n.manageExclusions,
      });
    });

    it('renders the table with correct fields', () => {
      const table = findTable();

      expect(table.exists()).toBe(true);
      expect(table.props('fields')).toEqual([
        {
          key: 'pattern',
          label: wrapper.vm.$options.i18n.patternLabel,
          tdClass: '!gl-align-middle',
        },
        {
          key: 'actions',
          label: wrapper.vm.$options.i18n.actionsLabel,
          thAlignRight: true,
          tdClass: 'gl-text-right !gl-align-middle',
        },
      ]);
    });

    it('renders table items correctly', () => {
      const expectedItems = [
        { id: 0, pattern: '*.log', isDeleting: false },
        { id: 1, pattern: 'node_modules/', isDeleting: false },
        { id: 2, pattern: 'secrets.json', isDeleting: false },
      ];

      expect(wrapper.vm.tableItems).toEqual(expectedItems);
    });

    it('renders delete buttons for each rule', () => {
      const deleteButtons = findDeleteButtons();

      expect(deleteButtons).toHaveLength(3);
    });
  });

  describe('empty state', () => {
    beforeEach(() => {
      wrapper = mountComponent({ exclusionRules: [] });
      // Mock the modal ref
      wrapper.vm.$refs.deleteModal = { show: jest.fn() };
    });

    it('shows empty state message when no rules exist', () => {
      const table = findTable();

      // Check that the empty-text prop is set to the component's i18n message
      expect(table.text()).toContain(wrapper.vm.$options.i18n.emptyStateMessage);
      expect(findCrudComponent().props('count')).toBe(0);
    });
  });

  describe('adding rules', () => {
    beforeEach(() => {
      // Mock the modal ref
      wrapper.vm.$refs.deleteModal = { show: jest.fn() };
      // Open the form by calling showForm method
      findCrudComponent().vm.showForm();
    });

    it('shows the add form when manage button is clicked', () => {
      expect(findAddForm().exists()).toBe(true);
      expect(findPatternInput().exists()).toBe(true);
      expect(findAddButton().exists()).toBe(true);
      expect(findCancelButton().exists()).toBe(true);
    });

    it('disables add button when pattern is empty', () => {
      const addButton = findAddButton();
      expect(addButton.exists()).toBe(true);
      expect(addButton.props('disabled')).toBe(true);
    });

    it('enables add button when pattern is provided', async () => {
      await findPatternInput().setValue('*.tmp');

      const addButton = findAddButton();
      expect(addButton.exists()).toBe(true);
      expect(addButton.props('disabled')).toBe(false);
    });

    it('adds a new rule when add button is clicked', async () => {
      const newPattern = '*.tmp';
      await findPatternInput().setValue(newPattern);
      await findAddButton().trigger('click');

      expect(wrapper.emitted('update')).toHaveLength(1);
      expect(wrapper.emitted('update')[0][0]).toEqual([
        '*.log',
        'node_modules/',
        'secrets.json',
        '*.tmp',
      ]);
    });

    it('shows success alert when rule is added', async () => {
      await findPatternInput().setValue('*.tmp');
      await findAddButton().trigger('click');

      expect(createAlert).toHaveBeenCalledWith({
        message: wrapper.vm.$options.i18n.ruleAddedMessage,
        variant: 'info',
      });
    });

    it('closes form when cancel button is clicked', async () => {
      await findCancelButton().trigger('click');

      expect(findAddForm().exists()).toBe(false);
    });

    it('adds rule when Enter key is pressed in input', async () => {
      await findPatternInput().setValue('*.tmp');
      await findPatternInput().trigger('keydown.enter');

      expect(wrapper.emitted('update')).toHaveLength(1);
      expect(wrapper.emitted('update')[0][0]).toContain('*.tmp');
    });
  });

  describe('deleting rules', () => {
    it('opens delete modal when delete button is clicked', async () => {
      const deleteButton = findDeleteButtons().at(0);

      // Mock the modal show method
      const mockShow = jest.fn();
      wrapper.vm.$refs.deleteModal = { show: mockShow };

      await deleteButton.trigger('click');

      // Check that the modal show method was called and ruleToDelete is set
      expect(mockShow).toHaveBeenCalled();
      expect(wrapper.vm.ruleToDelete).not.toBeNull();
      expect(wrapper.vm.ruleToDelete.pattern).toBe('*.log');
    });

    it('deletes a rule when confirmed in modal', async () => {
      const deleteButton = findDeleteButtons().at(1);
      await deleteButton.trigger('click');

      // Confirm deletion by calling the deleteRule method directly
      await wrapper.vm.deleteRule();

      expect(wrapper.emitted('update')).toHaveLength(1);
      expect(wrapper.emitted('update')[0][0]).toEqual([
        '*.log',
        'secrets.json', // node_modules/ removed
      ]);
    });

    it('shows success alert when rule is deleted', async () => {
      const deleteButton = findDeleteButtons().at(0);
      await deleteButton.trigger('click');

      // Call deleteRule method directly
      await wrapper.vm.deleteRule();

      expect(createAlert).toHaveBeenCalledWith({
        message: wrapper.vm.$options.i18n.ruleDeletedMessage,
        variant: 'info',
      });
    });

    it('shows correct rule in delete modal', async () => {
      const deleteButton = findDeleteButtons().at(1);
      await deleteButton.trigger('click');

      expect(wrapper.vm.ruleToDelete.pattern).toBe('node_modules/');
    });
  });

  describe('props watching', () => {
    it('updates internal rules when exclusionRules prop changes', async () => {
      const newRules = ['*.backup', 'cache/'];
      await wrapper.setProps({ exclusionRules: newRules });

      expect(wrapper.vm.rules).toEqual(newRules);
    });
  });

  describe('error handling', () => {
    beforeEach(() => {
      // Mock the modal ref
      wrapper.vm.$refs.deleteModal = { show: jest.fn() };
      // Open the form by calling showForm method
      findCrudComponent().vm.showForm();
    });

    it('shows error alert when adding fails', async () => {
      // Mock the emitUpdate method to throw an error
      const originalEmitUpdate = wrapper.vm.emitUpdate;
      wrapper.vm.emitUpdate = jest.fn(() => {
        throw new Error('Test error');
      });

      await findPatternInput().setValue('*.tmp');
      await findAddButton().trigger('click');

      expect(createAlert).toHaveBeenCalledWith({
        message: wrapper.vm.$options.i18n.addFailedMessage,
      });

      // Restore original method
      wrapper.vm.emitUpdate = originalEmitUpdate;
    });
  });
});
