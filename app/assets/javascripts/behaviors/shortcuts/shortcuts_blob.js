import { PROJECT_FILES_GO_TO_PERMALINK } from '~/behaviors/shortcuts/keybindings';
import {
  updateHistory,
  urlIsDifferent,
  urlContainsSha,
  getShaFromUrl,
} from '~/lib/utils/url_utility';
import { updateRefPortionOfTitle } from '~/repository/utils/title';

function eventHasModifierKeys(event) {
  // We ignore alt because I don't think alt clicks normally do anything special?
  return event.ctrlKey || event.metaKey || event.shiftKey;
}

function moveToFilePermalink() {
  const fileBlobPermalinkUrlElement = document.querySelector('.js-data-file-blob-permalink-url');
  const permalink = fileBlobPermalinkUrlElement && fileBlobPermalinkUrlElement.getAttribute('href');

  if (permalink) {
    if (urlIsDifferent(permalink)) {
      updateHistory({
        url: permalink,
        title: document.title,
      });
    }

    if (urlContainsSha({ url: permalink })) {
      updateRefPortionOfTitle(getShaFromUrl({ url: permalink }));
    }
  }
}

export function shortcircuitPermalinkButton() {
  const fileBlobPermalinkUrlElement = document.querySelector('.js-data-file-blob-permalink-url');
  const handleButton = (e) => {
    if (!eventHasModifierKeys(e)) {
      e.preventDefault();
      moveToFilePermalink();
    }
  };

  if (fileBlobPermalinkUrlElement) {
    fileBlobPermalinkUrlElement.addEventListener('click', handleButton);
  }
}

export default class ShortcutsBlob {
  constructor(shortcuts) {
    shortcuts.add(PROJECT_FILES_GO_TO_PERMALINK, () => moveToFilePermalink());
  }
}
