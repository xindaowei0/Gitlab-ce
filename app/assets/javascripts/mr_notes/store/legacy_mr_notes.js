import { defineStore } from 'pinia';
import mrNotes from '~/mr_notes/stores';

export const useMrNotes = defineStore('legacyMrNotes', {
  syncWith: {
    store: mrNotes,
    namespace: 'page',
  },
  state() {
    return {
      page: {
        mrMetadata: {},
      },
    };
  },
});
