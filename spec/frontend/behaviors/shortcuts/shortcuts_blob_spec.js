import ShortcutsBlob from '~/behaviors/shortcuts/shortcuts_blob';
import { PROJECT_FILES_GO_TO_PERMALINK } from '~/behaviors/shortcuts/keybindings';
import { moveToFilePermalink } from '~/blob/utils';

describe('ShortcutsBlob', () => {
  const shortcuts = {
    add: jest.fn(),
  };

  const init = () => {
    return new ShortcutsBlob(shortcuts);
  };

  beforeEach(() => {
    shortcuts.add.mockClear();
    window.gon = {};
  });

  describe('constructor', () => {
    it('adds the permalink shortcut', () => {
      init();

      expect(shortcuts.add).toHaveBeenCalledWith(
        PROJECT_FILES_GO_TO_PERMALINK,
        moveToFilePermalink,
      );
    });
  });
});
