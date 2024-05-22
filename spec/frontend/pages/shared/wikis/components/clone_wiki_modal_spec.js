import { shallowMount } from '@vue/test-utils';
import { GlButton, GlDisclosureDropdownItem, GlModal } from '@gitlab/ui';
import CloneWikiModal from '~/pages/shared/wikis/components/clone_wiki_modal.vue';

describe('DeleteWikiModal', () => {
  let wrapper;
  let glModalDirective;

  const createComponent = (propsData = {}) => {
    glModalDirective = jest.fn();

    wrapper = shallowMount(CloneWikiModal, {
      directives: {
        glModal: {
          bind(_, { value }) {
            glModalDirective(value);
          },
        },
      },
      provide: {
        wikiPath: 'wiki-path',
        cloneSshUrl: 'ssh://clone.url/path',
        cloneHttpUrl: 'http://clone.url/path',
        cloneLinkClass: '',
      },
      propsData: { ...propsData },
    });
  };

  const findCloneModal = () => wrapper.findComponent(GlModal);
  const findCloneButtonTrigger = () => wrapper.findComponent(GlButton);
  const findCloneListTrigger = () => wrapper.findComponent(GlDisclosureDropdownItem);

  it('renders a delete modal', () => {
    const modalId = 'clone-wiki-modal';

    createComponent();

    expect(findCloneModal().props('modalId')).toBe(modalId);
    expect(glModalDirective).toHaveBeenCalledWith(modalId);
  });

  it('shows correct title', () => {
    createComponent();

    expect(findCloneModal().props('title')).toBe('Clone Wiki repository');
  });

  it('shows correct content', () => {
    createComponent();

    expect(findCloneModal().text()).toContain('');
  });

  describe('setting `showAsDropdownItem`', () => {
    it('to false renders as button', () => {
      createComponent();

      expect(findCloneButtonTrigger().exists()).toBe(true);
      expect(findCloneListTrigger().exists()).toBe(false);
    });

    it('to true renders as list item', () => {
      createComponent({ showAsDropdownItem: true });

      expect(findCloneListTrigger().exists()).toBe(true);
      expect(findCloneButtonTrigger().exists()).toBe(false);
    });
  });
});
