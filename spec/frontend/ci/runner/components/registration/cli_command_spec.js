import CliCommand from '~/ci/runner/components/registration/cli_command.vue';
import ModalCopyButton from '~/vue_shared/components/modal_copy_button.vue';
import { shallowMountExtended } from 'helpers/vue_test_utils_helper';

describe('CliCommand', () => {
  let wrapper;

  const findPre = () => wrapper.find('pre');
  // use .textContent instead of .text() to capture whitespace that's visible in <pre>
  const getPreTextContent = () => findPre().element.textContent;
  const getClipboardText = () => wrapper.findComponent(ModalCopyButton).props('text');

  const createComponent = (props) => {
    wrapper = shallowMountExtended(CliCommand, {
      propsData: {
        ...props,
      },
    });
  };

  it('when rendering a command', () => {
    createComponent({
      prompt: '#',
      command: 'echo hi',
    });

    expect(getPreTextContent()).toBe('# echo hi');
    expect(getClipboardText()).toBe('echo hi');
  });

  it('when rendering a multi-line command', () => {
    createComponent({
      prompt: '#',
      command: ['git', ' --version'],
    });

    expect(getPreTextContent()).toBe('# git --version');
    expect(getClipboardText()).toBe('git --version');
  });

  it('when max height is provided', () => {
    createComponent({
      command: 'echo hi',
      maxHeight: '100px',
    });

    expect(findPre().attributes('style')).toBe('max-height: 100px;');
  });

  it('when command is missing', () => {
    createComponent({
      command: null,
    });

    expect(getPreTextContent()).toBe('');
    expect(getClipboardText()).toBe('');
  });
});
