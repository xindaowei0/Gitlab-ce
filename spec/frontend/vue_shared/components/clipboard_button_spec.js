import { GlButton } from '@gitlab/ui';
import { mount } from '@vue/test-utils';
import { nextTick } from 'vue';
import toast from '~/vue_shared/plugins/global_toast';
import ClipboardButton from '~/vue_shared/components/clipboard_button.vue';

jest.mock('lodash/uniqueId', () => (prefix) => (prefix ? `${prefix}1` : 1));
jest.mock('~/vue_shared/plugins/global_toast');

describe('clipboard button', () => {
  let wrapper;

  const defaultProps = {
    text: 'Text to copy',
    title: 'Title',
  };

  const createComponent = (props = {}, options = {}) => {
    wrapper = mount(ClipboardButton, {
      propsData: {
        ...defaultProps,
        ...props,
      },
      ...options,
    });
  };

  const findButton = () => wrapper.findComponent(GlButton);

  it('displays the clipobard button', () => {
    createComponent();

    expect(findButton().exists()).toBe(true);
  });

  it('displays slot content', () => {
    createComponent(
      {},
      {
        slots: {
          default: 'Foo bar',
        },
      },
    );

    expect(findButton().text()).toBe('Foo bar');
  });

  it('copies data to clipboard', () => {
    jest.spyOn(navigator.clipboard, 'writeText');

    createComponent();

    findButton().vm.$emit('click');

    expect(navigator.clipboard.writeText).toHaveBeenCalledWith('Text to copy');
  });

  it('shows toast alert for successful copy', async () => {
    createComponent();

    findButton().vm.$emit('click');

    await nextTick();

    expect(toast).toHaveBeenCalledWith('Copied');
  });

  it('shows toast alert for failed copy', async () => {
    jest.spyOn(navigator.clipboard, 'writeText').mockRejectedValue(new Error('I am an error'));

    createComponent();

    findButton().vm.$emit('click');

    await nextTick();
    await nextTick();

    expect(toast).toHaveBeenCalledWith('Copy failed. Please manually copy the value.');
  });

  it('formats gfm content and copies the data correctly', () => {
    jest.spyOn(navigator.clipboard, 'writeText');

    createComponent({
      text: 'copy me',
      gfm: '`path/to/file`',
      title: 'Copy this value',
      cssClass: 'btn-danger',
    });

    findButton().vm.$emit('click');

    expect(navigator.clipboard.writeText).toHaveBeenCalledWith(
      '{"text":"copy me","gfm":"`path/to/file`"}',
    );
  });
});
