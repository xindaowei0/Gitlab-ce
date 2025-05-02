import axios from '~/lib/utils/axios_utils';
import { useDiffsView } from '~/rapid_diffs/stores/diffs_view';
import { pinia } from '~/pinia/instance';

function htmlToElement(html) {
  const parser = new DOMParser();
  const doc = parser.parseFromString(html, 'text/html');
  return doc.body.firstChild;
}

export const LoadFileAdapter = {
  clicks: {
    async showChanges() {
      const { parallelView, showWhitespace } = useDiffsView(pinia);
      const { diffFileEndpoint } = this.app.appData;
      const { oldPath } = this.data;
      const url = new URL(diffFileEndpoint, window.location.origin);
      url.searchParams.set('path', oldPath);
      url.searchParams.set('ignore_whitespace_changes', !showWhitespace);
      if (parallelView) url.searchParams.set('view', 'parallel');
      const response = await axios.get(url);
      const node = htmlToElement(response.data);
      this.replaceWith(node);
    },
  },
};
