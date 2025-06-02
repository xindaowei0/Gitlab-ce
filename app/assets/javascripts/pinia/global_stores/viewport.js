import { defineStore } from 'pinia';
import { ref, computed } from 'vue';
import { isNarrowScreenMediaQuery } from '~/lib/utils/css_utils';

export const useViewport = defineStore('viewportStore', () => {
  const isNarrowScreen = ref(false);

  const updateIsNarrow = (matches) => {
    isNarrowScreen.value = matches;
  };

  const query = isNarrowScreenMediaQuery();
  updateIsNarrow(query.matches);

  query.addEventListener('change', (event) => {
    updateIsNarrow(event.matches);
  });

  return {
    isNarrowScreen: computed(() => isNarrowScreen.value),
  };
});
