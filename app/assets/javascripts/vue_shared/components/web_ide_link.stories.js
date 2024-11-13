import CEWebIdeLink from './web_ide_link.vue';

export default {
  component: CEWebIdeLink,
  title: 'vue_shared/components/web_ide_link',
};

const Template = (args, { argTypes }) => ({
  components: { CEWebIdeLink },

  props: Object.keys(argTypes),
  template: '<CEWebIdeLink v-bind="$props" />',
});

export const Default = Template.bind({});
Default.args = {
  isFork: false,
  needsToFork: false,
  needsToForkWithWebIde: false,
  gitpodEnabled: false,
  isBlob: false,
  showEditButton: false,
  showWebIdeButton: true,
  showGitpodButton: false,
  showPipelineEditorButton: false,
  editUrl: '',
  pipelineEditorUrl:
    '/qa-sandbox-562a63b00e52/qa-test-2024-11-12-14-26-03-0ba21e9be21b0f92/project-with-code-9d53f643766c6edc/-/ci/editor?branch_name=main',
  webIdeUrl:
    '/-/ide/project/qa-sandbox-562a63b00e52/qa-test-2024-11-12-14-26-03-0ba21e9be21b0f92/project-with-code-9d53f643766c6edc/edit/main/-/',
  webIdeText: '',
  gitpodUrl: '',
  gitpodText: '',
  disableForkModal: false,
  forkPath:
    '/qa-sandbox-562a63b00e52/qa-test-2024-11-12-14-26-03-0ba21e9be21b0f92/project-with-code-9d53f643766c6edc/-/forks/new',
  forkModalId: 'modal-confirm-fork-webide',
  webIdePromoPopoverImg:
    '/assets/web-ide-promo-popover-9e59939b3b450a7ea385a520971151abb09ddad46141c333d6dcc783b9b91522.svg',
  cssClasses: 'gl-w-full sm:gl-w-auto',
};
