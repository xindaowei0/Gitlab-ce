import { initMrPage } from '~/pages/projects/merge_requests/page';
import { DiffFile } from '~/rapid_diffs/diff_file';
import { DiffFileMounted } from '~/rapid_diffs/diff_file_mounted';
import { renderHtmlStreams } from '~/streaming/render_html_streams';
import { toPolyfillReadable } from '~/streaming/polyfills';

initMrPage();

const streamUrl = document.querySelector('[data-diffs-stream-url]');
if (streamUrl) {
  const request = fetch(streamUrl.dataset.diffsStreamUrl);
  renderHtmlStreams(
    [request.then((response) => toPolyfillReadable(response.body))],
    document.getElementById('stream-container'),
  );
}

customElements.define('diff-file', DiffFile);
customElements.define('diff-file-mounted', DiffFileMounted);
