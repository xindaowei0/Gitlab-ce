import { GlFormInputGroup, GlCollapsibleListbox, GlFormInput, GlButton } from '@gitlab/ui';
import { shallowMountExtended } from 'helpers/vue_test_utils_helper';
import RefSearchForm from '~/ref/components/ref_search_form.vue';

describe('RefSearchForm', () => {
  let wrapper;
  const networkPath = '/namespace/project/-/network/main';

  const createComponent = (props = {}) => {
    return shallowMountExtended(RefSearchForm, {
      propsData: {
        networkPath,
        ...props,
      },
      stubs: {
        GlFormInputGroup,
      },
    });
  };

  const findCollapsibleListbox = () => wrapper.findComponent(GlCollapsibleListbox);
  const findButton = () => wrapper.findComponent(GlButton);

  beforeEach(() => {
    // Mock window.location
    delete window.location;
    window.location = {
      search: '',
      origin: 'http://test.com',
      href: 'http://test.com',
    };

    wrapper = createComponent();
  });

  describe('component rendering', () => {
    it('renders the form with all required components', () => {
      expect(wrapper.find('form').exists()).toBe(true);
      expect(wrapper.findComponent(GlFormInputGroup).exists()).toBe(true);
      expect(findCollapsibleListbox().exists()).toBe(true);
      expect(wrapper.findComponent(GlFormInput).exists()).toBe(true);
      expect(findButton().exists()).toBe(true);
    });
  });

  describe('data initialization', () => {
    it('sets selectedOptionIndex to 0 by default', () => {
      expect(findCollapsibleListbox().props('selected')).toBe(0);
    });

    it('sets selectedOptionIndex to 1 when filter_ref is in URL', () => {
      // Mock window.location with filter_ref=1
      window.location.search = '?filter_ref=1';

      // Re-create component to pick up the new URL params
      wrapper = createComponent();

      expect(findCollapsibleListbox().props('selected')).toBe(1);
    });
  });
});
