import { GlTabs, GlTab } from '@gitlab/ui';
import { shallowMountExtended } from 'helpers/vue_test_utils_helper';
import ExclusionsTabs from '~/integrations/beyond_identity/components/exclusions_tabs.vue';

describe('ExclusionsTabs component', () => {
  let wrapper;
  const editPath = 'path/to/edit';

  const findTabs = () => wrapper.findComponent(GlTabs);
  const findAllTabs = () => wrapper.findAllComponents(GlTab);

  const createComponent = () =>
    shallowMountExtended(ExclusionsTabs, {
      provide: {
        editPath,
      },
      stubs: { GlTabs },
    });

  beforeEach(() => {
    wrapper = createComponent();
  });

  describe('default behavior', () => {
    it('renders a tabs component', () => {
      expect(findTabs().exists()).toBe(true);
    });

    it('renders a nav item for Settings', () => {
      const tab = findAllTabs().at(0);
      expect(tab.attributes('title')).toBe('Settings');
    });

    it('renders a tab for Exclusions', () => {
      const tab = findAllTabs().at(1);
      expect(tab.attributes('title')).toBe('Exclusions');
    });

    it('redirects to editPath when the first tab is clicked', async () => {
      const firstTab = findAllTabs().at(0);
      const assignMock = jest.fn();

      delete window.location;
      window.location = { assign: assignMock };

      await firstTab.vm.$emit('click');

      expect(assignMock).toHaveBeenCalledWith(editPath);
    });
  });
});
