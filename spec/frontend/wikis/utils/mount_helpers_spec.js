import { setHTMLFixture, resetHTMLFixture } from 'helpers/fixtures';
import { mountSidebarHeader } from '~/wikis/utils/mount_helpers';

describe('wikis/utils/mount_helpers', () => {
  describe('mountSidebarHeader', () => {
    beforeEach(() => {
      setHTMLFixture('<div class="js-wiki-sidebar-header"></div>');
    });

    afterEach(() => {
      resetHTMLFixture();
    });

    it('mounts WikiSidebarHeader component', () => {
      const vm = mountSidebarHeader();

      expect(vm).toBeDefined();
      expect(vm.$el.classList.contains('js-sidebar-wiki-toggle-close')).toBe(true);
    });

    it('returns false when mount point does not exist', () => {
      resetHTMLFixture();

      const result = mountSidebarHeader();

      expect(result).toBe(false);
    });

    it('renders the close button', () => {
      mountSidebarHeader();

      const button = document.querySelector('.js-sidebar-wiki-toggle-close');
      expect(button).not.toBeNull();
    });
  });
});
