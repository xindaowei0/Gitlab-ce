import { GlCollapsibleListbox, GlFormGroup } from '@gitlab/ui';
import { mount } from '@vue/test-utils';
import { nextTick } from 'vue';
import WorkItemBulkEditState from '~/work_items/components/work_item_bulk_edit/work_item_bulk_edit_state.vue';

describe('WorkItemBulkEditState component', () => {
  let wrapper;

  const createComponent = () => {
    wrapper = mount(WorkItemBulkEditState, {
      stubs: {
        GlFormGroup: true,
      },
    });
  };

  const findFormGroup = () => wrapper.findComponent(GlFormGroup);
  const findListbox = () => wrapper.findComponent(GlCollapsibleListbox);

  it('renders the form group', () => {
    createComponent();

    expect(findFormGroup().attributes('label')).toBe('State');
  });

  it('renders a header and reset button', () => {
    createComponent();

    expect(findListbox().props()).toMatchObject({
      headerText: 'Select state',
      resetButtonLabel: 'Reset',
    });
  });

  it('resets the selected state when the Reset button is clicked', async () => {
    createComponent();

    findListbox().vm.$emit('select', 'reopen');
    await nextTick();

    expect(findListbox().props('selected')).toBe('reopen');

    findListbox().vm.$emit('reset');
    await nextTick();

    expect(findListbox().props('selected')).toEqual([]);
    expect(wrapper.emitted('select')).toEqual([['reopen'], []]);
  });

  describe('listbox items', () => {
    it('renders all states', () => {
      createComponent();

      expect(findListbox().props('items')).toEqual([
        { text: 'Open', value: 'reopen' },
        { text: 'Closed', value: 'close' },
      ]);
    });
  });

  describe('listbox text', () => {
    describe('with no selected state', () => {
      it('renders "Select state"', () => {
        createComponent();

        expect(findListbox().props('toggleText')).toBe('Select state');
      });
    });

    describe('with selected state', () => {
      it.each`
        state       | text
        ${'reopen'} | ${'Open'}
        ${'close'}  | ${'Closed'}
      `('renders $text when state=$state', async ({ state, text }) => {
        createComponent();

        findListbox().vm.$emit('select', state);
        await nextTick();

        expect(findListbox().props('toggleText')).toBe(text);
      });
    });
  });
});
