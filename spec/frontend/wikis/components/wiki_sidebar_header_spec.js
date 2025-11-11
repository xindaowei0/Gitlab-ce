import { GlButton } from '@gitlab/ui';
import { shallowMountExtended } from 'helpers/vue_test_utils_helper';
import WikiSidebarHeader from '~/wikis/components/wiki_sidebar_header.vue';
import { toggleWikiSidebar } from '~/wikis/utils/sidebar_toggle';

jest.mock('~/wikis/utils/sidebar_toggle', () => ({
  toggleWikiSidebar: jest.fn(),
}));

describe('WikiSidebarHeader', () => {
  let wrapper;

  const createWrapper = () => {
    wrapper = shallowMountExtended(WikiSidebarHeader);
  };

  const findToggleButton = () => wrapper.findComponent(GlButton);

  beforeEach(() => {
    createWrapper();
  });

  it('renders close button', () => {
    expect(findToggleButton().exists()).toBe(true);
    expect(findToggleButton().props('icon')).toBe('chevron-double-lg-left');
    expect(findToggleButton().classes()).toContain('js-sidebar-wiki-toggle-close');
  });

  it('calls toggleWikiSidebar when clicked', async () => {
    await findToggleButton().vm.$emit('click');

    expect(toggleWikiSidebar).toHaveBeenCalledTimes(1);
  });
});
