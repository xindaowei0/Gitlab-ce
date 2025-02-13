import axios from '~/lib/utils/axios_utils';

const UNFOLD_COUNT = 20;

const getRequestParams = (expandDirection, [lineBefore, lineAfter]) => {
  switch (expandDirection) {
    case 'both':
      return {
        unfold: false,
        since: lineBefore.newLineNumber + 1,
        to: lineAfter.newLineNumber - 1,
        bottom: false,
        offset: lineBefore.newLineNumber - lineBefore.oldLineNumber,
      };
    case 'up':
      return {
        unfold: true,
        since: Math.max(lineAfter.newLineNumber - UNFOLD_COUNT - 1, 1),
        to: lineAfter.newLineNumber - 1,
        closest_line_number: lineBefore ? lineBefore.newLineNumber : 0,
        offset: lineAfter.newLineNumber - lineAfter.oldLineNumber,
        bottom: false,
      };
    case 'down':
      return {
        unfold: true,
        since: lineBefore.newLineNumber + 1,
        to: lineBefore.newLineNumber + UNFOLD_COUNT + 1,
        closest_line_number: lineAfter ? lineAfter.newLineNumber : 0,
        offset: lineBefore.newLineNumber - lineBefore.oldLineNumber,
        bottom: true,
      };
    default:
      // eslint-disable-next-line @gitlab/require-i18n-strings
      throw new Error('Invalid expand option provided');
  }
};

export const getLines = async ({ expandDirection, surroundingLines, blobDiffPath, view }) => {
  const params = getRequestParams(expandDirection, surroundingLines);
  const { data: lines } = await axios.get(blobDiffPath, { params: { ...params, view } });
  return lines;
};
