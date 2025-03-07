import { shallowMount } from '@vue/test-utils';
import { createTestingPinia } from '@pinia/testing';
import { nextTick } from 'vue';
import FileBrowser from '~/rapid_diffs/app/file_browser.vue';
import DiffsFileTree from '~/diffs/components/diffs_file_tree.vue';
import { useFileBrowser } from '~/diffs/stores/file_browser';

describe('FileBrowser', () => {
  let wrapper;

  const createComponent = ({ loadedFiles = {}, ...rest } = {}) => {
    const pinia = createTestingPinia();
    wrapper = shallowMount(FileBrowser, {
      pinia,
      propsData: {
        loadedFiles,
        ...rest,
      },
    });
  };

  it('passes down loaded files', () => {
    const loadedFiles = { foo: 1 };
    createComponent({ loadedFiles });
    expect(wrapper.findComponent(DiffsFileTree).props('loadedFiles')).toStrictEqual(loadedFiles);
  });

  it('is visible by default', () => {
    createComponent();
    expect(wrapper.findComponent(DiffsFileTree).exists()).toBe(true);
  });

  it('hides file browser', async () => {
    createComponent();
    useFileBrowser().browserVisible = false;
    await nextTick();
    expect(wrapper.findComponent(DiffsFileTree).exists()).toBe(false);
  });

  it('handles click', async () => {
    const file = { fileHash: 'foo' };
    createComponent();
    await wrapper.findComponent(DiffsFileTree).vm.$emit('clickFile', file);
    expect(wrapper.emitted('clickFile')).toStrictEqual([[file]]);
  });
});
