import wrapChildNodes from '~/vue_shared/components/source_viewer/plugins/wrap_child_nodes';
import wrapBidiChars from '~/vue_shared/components/source_viewer/plugins/wrap_bidi_chars';
import linkDependencies from '~/vue_shared/components/source_viewer/plugins/link_dependencies';
import { highlightContent } from '~/vue_shared/components/source_viewer/plugins/language_highlight';
import wrapLines from '~/vue_shared/components/source_viewer/plugins/mark_multiple_lines';

import { LINES_PER_CHUNK, NEWLINE, ROUGE_TO_HLJS_LANGUAGE_MAP } from '../constants';

const splitByLineBreaks = (content = '') => content.split(/\r?\n/);

const createChunk = (language, rawChunkLines, highlightedChunkLines = [], startingFrom = 0) => ({
  highlightedContent: highlightedChunkLines.join(NEWLINE),
  rawContent: rawChunkLines.join(NEWLINE),
  totalLines: rawChunkLines.length,
  startingFrom,
  language,
});

const splitIntoChunks = (language, rawContent, highlightedContent) => {
  const result = [];
  const splitRawContent = splitByLineBreaks(rawContent);
  const splitHighlightedContent = splitByLineBreaks(highlightedContent);

  for (let i = 0; i < splitRawContent.length; i += LINES_PER_CHUNK) {
    const chunkIndex = Math.floor(i / LINES_PER_CHUNK);
    const highlightedChunk = splitHighlightedContent.slice(i, i + LINES_PER_CHUNK);
    const rawChunk = splitRawContent.slice(i, i + LINES_PER_CHUNK);
    result[chunkIndex] = createChunk(language, rawChunk, highlightedChunk, i);
  }

  return result;
};

const highlightPlugins = (fileType, rawContent, shouldWrapLines) => {
  const plugins = [
    wrapChildNodes,
    wrapBidiChars,
    (result) => linkDependencies(result, fileType, rawContent),
  ];
  if (shouldWrapLines) {
    plugins.push(wrapLines);
  }
  return plugins;
};

const highlight = async (fileType, rawContent, lang) => {
  const language = ROUGE_TO_HLJS_LANGUAGE_MAP[lang.toLowerCase()];
  let highlightedChunks;

  if (language) {
    const plugins = highlightPlugins(fileType, rawContent, true);
    const highlightedContent = await highlightContent(lang, rawContent, plugins);
    highlightedChunks = splitIntoChunks(language, rawContent, highlightedContent);
  }

  return highlightedChunks;
};

export { highlight, splitIntoChunks };
