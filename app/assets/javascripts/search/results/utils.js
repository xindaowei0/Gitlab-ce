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
  MAX_GAP,
} from './constants';

/**
 * Checks if a language is unsupported for syntax highlighting
 * @param {string} language - The language to check
 * @returns {boolean} - True if the language is unsupported
 */
export const isUnsupportedLanguage = (language) => {
  const mappedLanguage = ROUGE_TO_HLJS_LANGUAGE_MAP[language];
  const supportedLanguages = Object.keys(languageLoader);
  const isUnsupported = !supportedLanguages.includes(mappedLanguage);
  return LEGACY_FALLBACKS.includes(language) || isUnsupported;
};

/**
 * Marks the search terms in a string
 * @param {string} str - The string to mark
 * @param {Array} highlights - Array of start/end positions for search matches
 * @returns {string} - String with search terms marked
 */
export const markSearchTerm = (str = '', highlights = []) => {
  if (!str || !highlights?.length) return str;

  const chars = str.split('');
  [...highlights].reverse().forEach((currentHighlight) => {
    const [start, end] = currentHighlight;
    chars.splice(end, 0, HIGHLIGHT_MARK);
    chars.splice(start, 0, HIGHLIGHT_MARK);
  });

  return chars.join('');
};

/**
 * Cleans a line of text and marks search terms
 * @param {Object} params - Input parameters
 * @param {string} params.text - Text to clean
 * @param {Array} params.highlights - Highlight positions
 * @returns {string} - Cleaned text with search terms marked
 */
export const cleanLineAndMark = ({ text, highlights } = {}) => {
  const parsedText = highlights?.length > 0 ? markSearchTerm(text, highlights) : text;
  return parsedText?.replace(/(\r\n|\r|\n)+/g, '');
};

/**
 * Converts invisible markers to HTML highlights
 * @param {string} highlightedString - String with invisible markers
 * @returns {string} - String with HTML highlights
 */
export const highlightSearchTerm = (highlightedString) => {
  if (!highlightedString || highlightedString.length === 0) {
    return '';
  }
  const pattern = new RegExp(`${HIGHLIGHT_MARK_REGEX}(.+?)${HIGHLIGHT_MARK_REGEX}`, 'g');
  return highlightedString.replace(pattern, `${HIGHLIGHT_HTML_START}$1${HIGHLIGHT_HTML_END}`);
};

/**
 * Determines the optimal text region to keep based on highlights, strictly enforcing max length
 * @param {string} text - Original text
 * @param {Array} highlights - Array of highlight positions
 * @returns {Object} - Boundaries and flags for truncation
 */
const determineOptimalTextRegion = (text, highlights) => {
  if (!text || text.length <= MAXIMUM_LINE_LENGTH) {
    return {
      startPos: 0,
      endPos: text.length,
      addLeadingEllipsis: false,
      addTrailingEllipsis: false,
    };
  }

  // If no highlights, show beginning of text
  if (!highlights || highlights.length === 0) {
    return {
      startPos: 0,
      endPos: MAXIMUM_LINE_LENGTH,
      addLeadingEllipsis: false,
      addTrailingEllipsis: true,
    };
  }

  // Find the first cluster of short highlights
  const sortedHighlights = [...highlights].sort((a, b) => a[0] - b[0]);

  // First, try to find a cluster of highlights that's shorter than the maximum length
  const clusters = [];
  let currentCluster = [sortedHighlights[0]];

  for (let i = 1; i < sortedHighlights.length; i += 1) {
    const prevHighlight = currentCluster[currentCluster.length - 1];
    const currentHighlight = sortedHighlights[i];

    // If highlights are close enough and don't exceed max length, add to current cluster
    if (
      currentHighlight[0] - prevHighlight[1] <= MAX_GAP &&
      currentHighlight[1] - currentCluster[0][0] <= MAXIMUM_LINE_LENGTH
    ) {
      currentCluster.push(currentHighlight);
    } else {
      // Otherwise start a new cluster
      clusters.push([...currentCluster]);
      currentCluster = [currentHighlight];
    }
  }

  // Add the last cluster
  if (currentCluster.length > 0) {
    clusters.push(currentCluster);
  }

  // If we found any clusters, use the first one that fits in maximum length
  for (const cluster of clusters) {
    const clusterStart = cluster[0][0];
    const clusterEnd = cluster[cluster.length - 1][1];

    // If cluster fits in our window, use it
    if (clusterEnd - clusterStart <= MAXIMUM_LINE_LENGTH) {
      // If there's room for context, add some
      const remainingSpace = MAXIMUM_LINE_LENGTH - (clusterEnd - clusterStart);
      const contextBefore = Math.min(remainingSpace / 2, clusterStart);

      return {
        startPos: Math.max(0, clusterStart - contextBefore),
        endPos: Math.min(text.length, clusterStart - contextBefore + MAXIMUM_LINE_LENGTH),
        addLeadingEllipsis: clusterStart - contextBefore > 0,
        addTrailingEllipsis: clusterStart - contextBefore + MAXIMUM_LINE_LENGTH < text.length,
      };
    }
  }

  // If no suitable cluster found, just use the first highlight
  const firstHighlight = sortedHighlights[0];
  const [start, end] = firstHighlight;
  const highlightLength = end - start;

  // If the highlight itself is longer than our maximum length, just show the beginning
  if (highlightLength >= MAXIMUM_LINE_LENGTH) {
    return {
      startPos: start,
      endPos: start + MAXIMUM_LINE_LENGTH,
      addLeadingEllipsis: start > 0,
      addTrailingEllipsis: true,
    };
  }

  // If it's a shorter highlight, center around it
  const remainingSpace = MAXIMUM_LINE_LENGTH - highlightLength;
  const contextBefore = Math.min(remainingSpace / 2, start);

  return {
    startPos: Math.max(0, start - contextBefore),
    endPos: Math.min(text.length, start - contextBefore + MAXIMUM_LINE_LENGTH),
    addLeadingEllipsis: start - contextBefore > 0,
    addTrailingEllipsis: start - contextBefore + MAXIMUM_LINE_LENGTH < text.length,
  };
};

/**
 * Truncates HTML content while preserving HTML structure using DOMParser
 * @param {string} html - HTML content to truncate
 * @param {string} originalText - Original text before highlighting
 * @param {Array} highlights - Array of highlight positions
 * @returns {string} - Truncated HTML content
 */
export const truncateHtml = (html, originalText, highlights) => {
  if (!html || !html.trim() || html.length <= MAXIMUM_LINE_LENGTH) return html;

  const { startPos, endPos, addLeadingEllipsis, addTrailingEllipsis } = determineOptimalTextRegion(
    originalText,
    highlights,
  );

  // We need to adjust highlight positions to account for truncation
  const truncatedHighlights = [];
  for (const [start, end] of highlights) {
    if (end > startPos && start < endPos) {
      const adjustedStart = Math.max(0, start - startPos);
      const adjustedEnd = Math.min(endPos - startPos, end - startPos);
      truncatedHighlights.push([adjustedStart, adjustedEnd]);
    }
  }

  let truncatedText = originalText.substring(startPos, endPos);
  if (addLeadingEllipsis) {
    truncatedText = ELLIPSIS + truncatedText;
    for (let i = 0; i < truncatedHighlights.length; i += 1) {
      truncatedHighlights[i] = [truncatedHighlights[i][0] + 1, truncatedHighlights[i][1] + 1];
    }
  }
  if (addTrailingEllipsis) {
    truncatedText += ELLIPSIS;
  }

  const markedText = markSearchTerm(truncatedText, truncatedHighlights);
  const highlightedText = highlightSearchTerm(markedText);

  const parser = new DOMParser();
  const doc = parser.parseFromString(`<div>${html}</div>`, 'text/html');
  const container = doc.body.firstChild;

  let rootElement = container.firstChild;
  while (rootElement && rootElement.nodeType !== Node.ELEMENT_NODE) {
    rootElement = rootElement.nextSibling;
  }

  let wrappedHighlightedText = highlightedText;
  if (rootElement) {
    const tagName = rootElement.tagName.toLowerCase();
    const classNames = rootElement.className;
    wrappedHighlightedText = `<${tagName}${classNames ? ` class="${classNames}"` : ''}>${highlightedText}</${tagName}>`;
  }
  return wrappedHighlightedText;
};

/**
 * Highlights code syntax first, then truncates while preserving HTML structure
 * @param {Object} linesData - Data about the line to highlight
 * @returns {Promise<string>} - Highlighted and truncated HTML
 */
export const initLineHighlight = async (linesData) => {
  const { line, fileUrl } = linesData;
  let { language } = linesData;

  if (fileUrl.endsWith('.gleam')) {
    language = 'gleam';
  }

  const originalText = line.text;
  const highlights = line.highlights || [];

  if (isUnsupportedLanguage(language)) {
    const cleanedLine = cleanLineAndMark(line);
    const highlightedSearchTerm = highlightSearchTerm(cleanedLine);
    return truncateHtml(highlightedSearchTerm, originalText, highlights);
  }

  const cleanedLine = cleanLineAndMark(line);
  const resultData = await highlight(null, cleanedLine, language);
  const highlightedCode = resultData[0].highlightedContent;
  const withHighlightedSearchTerm = highlightSearchTerm(highlightedCode);
  return truncateHtml(withHighlightedSearchTerm, originalText, highlights);
};
