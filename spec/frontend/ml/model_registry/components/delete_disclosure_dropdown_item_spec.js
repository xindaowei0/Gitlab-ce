import { GlModal, GlDisclosureDropdownItem } from '@gitlab/ui';
import { shallowMountExtended } from 'helpers/vue_test_utils_helper';
import DeleteDisclosureDropdownItem from '~/ml/model_registry/components/delete_disclosure_dropdown_item.vue';

describe('DeleteButton', () => {
  let wrapper;

  const findModal = () => wrapper.findComponent(GlModal);
  const findDeleteButton = () => wrapper.findComponent(GlDisclosureDropdownItem);
  const findModalText = () => wrapper.findByText('modal body');
  const findNote = () => wrapper.findByTestId('confirmation-note');

  const createWrapper = (additionalProps = {}) => {
    return shallowMountExtended(DeleteDisclosureDropdownItem, {
      propsData: {
        deleteConfirmationText: 'modal body',
        actionPrimaryText: 'Delete!',
        modalTitle: 'modal title',
        ...additionalProps,
      },
    });
  };

  it('mounts the modal', () => {
    wrapper = createWrapper();
    expect(findModal().exists()).toBe(true);
  });

  it('mounts the button', () => {
    wrapper = createWrapper();
    expect(findDeleteButton().exists()).toBe(true);
  });

  describe('when modal is opened', () => {
    it('displays modal title', () => {
      wrapper = createWrapper();
      expect(findModal().props('title')).toBe('modal title');
    });

    it('displays modal body', () => {
      wrapper = createWrapper();
      expect(findModalText().exists()).toBe(true);
    });

    it('does not display modal note', () => {
      wrapper = createWrapper();
      expect(findNote().exists()).toBe(false);
    });

    it('displays modal note', () => {
      wrapper = createWrapper({ deleteConfirmationNote: 'modal note' });
      expect(findNote().text()).toBe('Note:\n        modal note');
    });

    it('submits the form when primary action is clicked', () => {
      wrapper = createWrapper();
      findModal().vm.$emit('primary');

      expect(wrapper.emitted('confirm-deletion').length).toEqual(1);
    });
  });
});
