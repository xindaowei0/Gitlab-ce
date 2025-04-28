import Vue from 'vue';
import { getLocationHash } from '~/lib/utils/url_utility';

export const lineState = Vue.observable({
  currentLineNumber: null,
});

export const updateLineNumber = (lineNumber) => {
  lineState.currentLineNumber = lineNumber;
};

export const initializeLineNumberFromUrl = () => {
  const hash = getLocationHash();
  if (hash && hash.startsWith('L')) {
    const lineNumber = parseInt(hash.substring(1), 10);
    if (!Number.isNaN(lineNumber)) {
      updateLineNumber(lineNumber);
    }
  }
};
