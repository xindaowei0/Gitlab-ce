import TabContentLoadingIndicator from './tab_content_loading_indicator.vue';
import TabContentLoadingError from './tab_content_loading_error.vue';

export const createAsyncTabContentWrapper = (component) => {
  return {
    loading: TabContentLoadingIndicator,
    error: TabContentLoadingError,
    component,
  };
};
