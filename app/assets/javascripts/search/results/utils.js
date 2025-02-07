import {
  LEGACY_FALLBACKS,
  ROUGE_TO_HLJS_LANGUAGE_MAP,
} from '~/vue_shared/components/source_viewer/constants';
import languageLoader from '~/content_editor/services/highlight_js_language_loader';
import { highlight } from '~/vue_shared/components/source_viewer/workers/highlight_utils';
import {
  HIGHLIGHT_MARK,
  HIGHLIGHT_MARK_REGEX,
  HIGHLIGHT_HTML_START,
  HIGHLIGHT_HTML_END,
  MAXIMUM_LINE_LENGTH,
  ELLIPSIS,
} from './constants';

export const isUnsupportedLanguage = (language) => {
  const mappedLanguage = ROUGE_TO_HLJS_LANGUAGE_MAP[language];
  const supportedLanguages = Object.keys(languageLoader);
  const isUnsupported = !supportedLanguages.includes(mappedLanguage);
  return LEGACY_FALLBACKS.includes(language) || isUnsupported;
};

export const markSearchTerm = (str = '', highlights = []) => {
  const chars = str.split('');
  [...highlights].reverse().forEach((highligh) => {
    const [start, end] = highligh;
    chars.splice(end + 1, 0, HIGHLIGHT_MARK);
    chars.splice(start, 0, HIGHLIGHT_MARK);
  });

  return chars.join('');
};

export const cleanLineAndMark = ({ text, highlights } = {}) => {
  const parsedText = highlights?.length > 0 ? markSearchTerm(text, highlights) : text;
  return parsedText.replace(/\r?\n/, '');
};

export const highlightSearchTerm = (highlightedString) => {
  if (highlightedString.length === 0) {
    return '';
  }

  const pattern = new RegExp(`${HIGHLIGHT_MARK_REGEX}(.+?)${HIGHLIGHT_MARK_REGEX}`, 'g');

  const result = highlightedString.replace(
    pattern,
    `${HIGHLIGHT_HTML_START}$1${HIGHLIGHT_HTML_END}`,
  );

  return result;
};

export function truncateLine(line) {
  const { text, highlights } = line;

  // this method will try to truncate line.text in a way that if there are highlights it will try to put the highlights in the center and truncate line on both sides
  if (!text || text.length <= MAXIMUM_LINE_LENGTH) {
    return line;
  }

  // If no highlights, simply truncate from the end
  if (!highlights?.length) {
    return {
      ...line,
      text: text.slice(0, MAXIMUM_LINE_LENGTH),
    };
  }

  const highlightCenter =
    highlights.reduce((center, [start, end]) => {
      const highlightLength = end - start;
      const highlightMidpoint = start + highlightLength / 2;
      return center + highlightMidpoint * highlightLength;
    }, 0) / highlights.reduce((total, [start, end]) => total + (end - start), 0);

  if (!Number.isFinite(highlightCenter)) {
    const simpleCenter =
      highlights.reduce((sum, [start, end]) => sum + (start + end) / 2, 0) / highlights.length;
    return {
      ...line,
      text: text.slice(
        Math.max(0, Math.floor(simpleCenter - MAXIMUM_LINE_LENGTH / 2)),
        Math.min(text.length, Math.floor(simpleCenter + MAXIMUM_LINE_LENGTH / 2)),
      ),
      highlights: highlights.map(([start, end]) => [
        Math.max(0, start - Math.floor(simpleCenter - MAXIMUM_LINE_LENGTH / 2)),
        Math.min(MAXIMUM_LINE_LENGTH, end - Math.floor(simpleCenter - MAXIMUM_LINE_LENGTH / 2)),
      ]),
    };
  }

  // Calculate how much text we need to keep on each side of the center
  const halfLength = Math.floor(MAXIMUM_LINE_LENGTH / 2);

  let startPos = Math.max(0, Math.floor(highlightCenter - halfLength));
  let endPos = Math.min(text.length, Math.floor(highlightCenter + halfLength));

  // Adjust positions to ensure we don't split in the middle of a highlight
  for (const [start, end] of highlights) {
    if (startPos > start && startPos < end) {
      startPos = start;
    }
    if (endPos > start && endPos < end) {
      endPos = end;
    }
  }

  // Adjust highlight positions relative to new truncated text
  let adjustedHighlights = highlights
    .filter(([start, end]) => end >= startPos && start <= endPos)
    .map(([start, end]) => [
      Math.max(0, start - startPos),
      Math.min(end - startPos, MAXIMUM_LINE_LENGTH),
    ]);

  // before we slice the text and return it we need to attach "..." in the place where we cut part of the text if startPos is 0 then we only add "..." at the end if we cut text on bot sides we add "..." and if we cut the beginning of the line we add the dots at the beginning
  let truncatedText = text.slice(startPos, endPos);
  const ellipsis = ELLIPSIS;

  // Add ellipsis based on where we truncated
  if (startPos > 0 && endPos < text.length) {
    // Text was cut on both sides
    truncatedText = `${ellipsis}${truncatedText}${ellipsis}`;
    // Adjust highlight positions to account for starting ellipsis
    adjustedHighlights = adjustedHighlights.map((partialHighlight) => {
      return [partialHighlight[0] + ellipsis.length, partialHighlight[1] + ellipsis.length];
    });
  } else if (startPos > 0) {
    // Text was cut at the beginning
    truncatedText = `${ellipsis}${truncatedText}`;
    // Adjust highlight positions to account for ellipsis
    adjustedHighlights = adjustedHighlights.map((partialHighlight) => {
      return [partialHighlight[0] + ellipsis.length, partialHighlight[1] + ellipsis.length];
    });
  } else if (endPos < text.length) {
    // Text was cut at the end
    truncatedText = `${truncatedText}${ellipsis}`;
  }

  return {
    ...line,
    text: truncatedText,
    highlights: adjustedHighlights,
  };
}

export const initLineHighlight = async (linesData) => {
  const { line, fileUrl } = linesData;
  let { language } = linesData;
  const modifiedLine = truncateLine(line);

  if (fileUrl.endsWith('.gleam')) {
    language = 'gleam';
  }

  if (isUnsupportedLanguage(language)) {
    return modifiedLine.text;
  }

  const resultData = await highlight(null, cleanLineAndMark(modifiedLine), language);

  const withHighlightedSearchTerm = highlightSearchTerm(resultData[0].highlightedContent);
  return withHighlightedSearchTerm;
};
