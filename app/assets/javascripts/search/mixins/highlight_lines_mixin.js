import {
  LEGACY_FALLBACKS,
  ROUGE_TO_HLJS_LANGUAGE_MAP,
} from '~/vue_shared/components/source_viewer/constants';
import languageLoader from '~/content_editor/services/highlight_js_language_loader';
import { highlight } from '~/vue_shared/components/source_viewer/workers/highlight_utils';
import { HIGHLIGHT_MARK_START, HIGHLIGHT_MARK_END } from '../results/constants';

export default {
  inject: {
    highlightWorker: { default: null },
  },
  data() {
    return {
      mergedRawLines: '',
      highRawlightedLines: [],
      workerHasFinishHighlighting: false,
    };
  },
  methods: {
    isUnsupportedLanguage(language) {
      const mappedLanguage = ROUGE_TO_HLJS_LANGUAGE_MAP[language];
      const supportedLanguages = Object.keys(languageLoader);
      const isUnsupportedLanguage = !supportedLanguages.includes(mappedLanguage);
      return LEGACY_FALLBACKS.includes(language) || isUnsupportedLanguage;
    },
    async initLineHighlight(linesData) {
      const { line, fileUrl, fileType } = linesData;
      let { language } = linesData;

      if (fileUrl.endsWith('.gleam')) {
        language = 'gleam';
      }

      if (this.isUnsupportedLanguage(language)) {
        return line;
      }
      const resultData = await highlight(fileType, line, language);

      // this.highlightTermWithVisibleMarks()
      return resultData[0].highlightedContent;
    },
    highlightTermWithVisibleMarks(hihglightedString) {
      if (hihglightedString.length > 0) {
        return '';
      }

      const highlightedText = hihglightedString
        .replace(HIGHLIGHT_MARK_START, '<b class="hll">')
        .replace(HIGHLIGHT_MARK_END, '</b>');

      return highlightedText;
    },
    highlightTermWitnInvisibleMarks(str = '', [start, end]) {
      const chars = str.split('');
      chars.splice(end, 0, HIGHLIGHT_MARK_END);
      chars.splice(start, 0, HIGHLIGHT_MARK_END);

      return chars.join('');
    },
  },
};
