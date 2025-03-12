import { shallowMountExtended } from 'helpers/vue_test_utils_helper';
import { createAsyncTabContentWrapper } from '~/usage_quotas/components/async_tab_content_wrapper/';
import TabContentLoadingIndicator from '~/usage_quotas/components/async_tab_content_wrapper/tab_content_loading_indicator.vue';
import TabContentLoadingError from '~/usage_quotas/components/async_tab_content_wrapper/tab_content_loading_error.vue';

describe('createAsyncTabContentWrapper', () => {
  /** @type {import('helpers/vue_test_utils_helper').ExtendedWrapper} */
  let wrapper;

  const findLoading = () => wrapper.findComponent(TabContentLoadingIndicator);
  const findError = () => wrapper.findComponent(TabContentLoadingError);

  const createComponent = (component) => {
    wrapper = shallowMountExtended(createAsyncTabContentWrapper(component), {
      stub: {
        GlAlert: null,
      },
    });
  };

  it('creates a config', () => {
    const component = {};
    const result = createAsyncTabContentWrapper(component);

    expect(result).toEqual({
      component,
      loading: TabContentLoadingIndicator,
      error: TabContentLoadingError,
    });
  });

  it('shows the loading', () => {
    createComponent(new Promise(() => {}));
    expect(findLoading().exists).toBe(true);
  });

  it('shows the failure', () => {
    createComponent(Promise.reject(Error(null)));
    expect(findError().exists).toBe(true);
  });

  it('shows the result', () => {
    createComponent(Promise.resolve({ template: '<div>42</div>' }));
    expect(wrapper.text).toBe('42');
  });
});
