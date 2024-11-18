import MarkdownField from './field.vue';

export default {
  component: MarkdownField,
  title: 'vue_shared/components/markdown/field',
};

const Template = (args, { argTypes }) => ({
  components: { MarkdownField },

  props: Object.keys(argTypes),
  template: '<MarkdownField v-bind="$props" />',
});

export const Default = Template.bind({});
Default.args = {
  textareaValue: '',
  markdownDocsPath: '/help/user/markdown.md',
  isSubmitting: false,
  markdownPreviewPath:
    '/qa-sandbox-136011a5d5e7/qa-test-2024-11-12-14-26-03-11787efe685f4b43/default-mr-template-project-1a6f3daa8431aae1/-/preview_markdown?target_id=1&target_type=MergeRequest',
  enablePreview: true,
  addSpacingClasses: false,
  removeBorder: true,
  supportsQuickActions: true,
  canAttachFile: true,
  uploadsPath:
    '/qa-sandbox-136011a5d5e7/qa-test-2024-11-12-14-26-03-11787efe685f4b43/default-mr-template-project-1a6f3daa8431aae1/uploads',
  enableAutocomplete: true,
  autocompleteDataSources: {
    vulnerabilities:
      '/qa-sandbox-136011a5d5e7/qa-test-2024-11-12-14-26-03-11787efe685f4b43/default-mr-template-project-1a6f3daa8431aae1/-/autocomplete_sources/vulnerabilities',
    members:
      '/qa-sandbox-136011a5d5e7/qa-test-2024-11-12-14-26-03-11787efe685f4b43/default-mr-template-project-1a6f3daa8431aae1/-/autocomplete_sources/members?type=MergeRequest&type_id=1',
    issues:
      '/qa-sandbox-136011a5d5e7/qa-test-2024-11-12-14-26-03-11787efe685f4b43/default-mr-template-project-1a6f3daa8431aae1/-/autocomplete_sources/issues',
    mergeRequests:
      '/qa-sandbox-136011a5d5e7/qa-test-2024-11-12-14-26-03-11787efe685f4b43/default-mr-template-project-1a6f3daa8431aae1/-/autocomplete_sources/merge_requests',
    labels:
      '/qa-sandbox-136011a5d5e7/qa-test-2024-11-12-14-26-03-11787efe685f4b43/default-mr-template-project-1a6f3daa8431aae1/-/autocomplete_sources/labels?type=MergeRequest&type_id=1',
    milestones:
      '/qa-sandbox-136011a5d5e7/qa-test-2024-11-12-14-26-03-11787efe685f4b43/default-mr-template-project-1a6f3daa8431aae1/-/autocomplete_sources/milestones',
    commands:
      '/qa-sandbox-136011a5d5e7/qa-test-2024-11-12-14-26-03-11787efe685f4b43/default-mr-template-project-1a6f3daa8431aae1/-/autocomplete_sources/commands?type=MergeRequest&type_id=1',
    snippets:
      '/qa-sandbox-136011a5d5e7/qa-test-2024-11-12-14-26-03-11787efe685f4b43/default-mr-template-project-1a6f3daa8431aae1/-/autocomplete_sources/snippets',
    contacts:
      '/qa-sandbox-136011a5d5e7/qa-test-2024-11-12-14-26-03-11787efe685f4b43/default-mr-template-project-1a6f3daa8431aae1/-/autocomplete_sources/contacts?type=MergeRequest&type_id=1',
    wikis:
      '/qa-sandbox-136011a5d5e7/qa-test-2024-11-12-14-26-03-11787efe685f4b43/default-mr-template-project-1a6f3daa8431aae1/-/autocomplete_sources/wikis',
  },
  line: null,
  lines: [],
  note: {},
  canSuggest: false,
  helpPagePath: '',
  showSuggestPopover: false,
  showCommentToolBar: true,
  restrictedToolBarItems: [],
  showContentEditorSwitcher: true,
  drawioEnabled: false,
};
