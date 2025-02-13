import { getLines } from '~/rapid_diffs/expand_lines/get_lines';
import { DiffLineRow } from '~/rapid_diffs/expand_lines/diff_line_row';

const getSurroundingLines = (hunkHeaderRow) => {
  const wrapperElements = Array.from(hunkHeaderRow.parentElement.children);
  const rowIndex = wrapperElements.indexOf(hunkHeaderRow);
  const lineBefore = wrapperElements.slice(0, rowIndex).findLast((el) => 'hunkLines' in el.dataset);
  const lineAfter = wrapperElements
    .slice(rowIndex, wrapperElements.length)
    .find((el) => 'hunkLines' in el.dataset);
  return [lineBefore, lineAfter].map((lineRow) => (lineRow ? new DiffLineRow(lineRow) : null));
};

const viewersMap = {
  text_inline: 'text',
  text_parallel: 'parallel',
};

export const ExpandLinesAdapter = {
  clicks: {
    async expandLines(event, button) {
      const { expandDirection } = button.dataset;
      const hunkHeaderRow = button.closest('tr');

      if (hunkHeaderRow.dataset.loading) return;
      hunkHeaderRow.dataset.loading = expandDirection;
      button.setAttribute('disabled', 'disabled');

      const { blobDiffPath } = this.data;
      const lines = await getLines({
        expandDirection,
        surroundingLines: getSurroundingLines(hunkHeaderRow),
        blobDiffPath,
        view: viewersMap[this.viewer],
      });

      // eslint-disable-next-line no-unsanitized/method
      hunkHeaderRow.insertAdjacentHTML('afterend', lines);
      hunkHeaderRow.remove();
    },
  },
};
