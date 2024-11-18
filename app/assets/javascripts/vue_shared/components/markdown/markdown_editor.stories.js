import MarkdownEditor from './markdown_editor.vue';

export default {
  component: MarkdownEditor,
  title: 'vue_shared/components/markdown/markdown_editor',
};

const Template = (args, { argTypes }) => ({
  components: { MarkdownEditor },

  props: Object.keys(argTypes),
  template: '<MarkdownEditor v-bind="$props" />',
});

export const Default = Template.bind({});
Default.args = {
  value: '',
  setFacade: null,
  renderMarkdownPath:
    '/qa-sandbox-35855de66959/qa-test-2024-11-18-18-09-04-eb92f269add98a52/project-with-merge-request-11646305a8b6e4e4/-/preview_markdown?target_id=1&target_type=MergeRequest',
  uploadsPath:
    '/qa-sandbox-35855de66959/qa-test-2024-11-18-18-09-04-eb92f269add98a52/project-with-merge-request-11646305a8b6e4e4/uploads',
  enableContentEditor: true,
  formFieldProps: {
    'aria-label': 'Comment',
    placeholder: 'Write a comment or drag your files here…',
    id: 'note-body',
    name: 'note[note]',
    class: 'js-note-text note-textarea js-gfm-input markdown-area',
    'data-testid': 'comment-field',
  },
  autofocus: false,
  enableAutocomplete: true,
  autocompleteDataSources: {
    vulnerabilities:
      '/qa-sandbox-35855de66959/qa-test-2024-11-18-18-09-04-eb92f269add98a52/project-with-merge-request-11646305a8b6e4e4/-/autocomplete_sources/vulnerabilities',
    members:
      '/qa-sandbox-35855de66959/qa-test-2024-11-18-18-09-04-eb92f269add98a52/project-with-merge-request-11646305a8b6e4e4/-/autocomplete_sources/members?type=MergeRequest&type_id=1',
    issues:
      '/qa-sandbox-35855de66959/qa-test-2024-11-18-18-09-04-eb92f269add98a52/project-with-merge-request-11646305a8b6e4e4/-/autocomplete_sources/issues',
    mergeRequests:
      '/qa-sandbox-35855de66959/qa-test-2024-11-18-18-09-04-eb92f269add98a52/project-with-merge-request-11646305a8b6e4e4/-/autocomplete_sources/merge_requests',
    labels:
      '/qa-sandbox-35855de66959/qa-test-2024-11-18-18-09-04-eb92f269add98a52/project-with-merge-request-11646305a8b6e4e4/-/autocomplete_sources/labels?type=MergeRequest&type_id=1',
    milestones:
      '/qa-sandbox-35855de66959/qa-test-2024-11-18-18-09-04-eb92f269add98a52/project-with-merge-request-11646305a8b6e4e4/-/autocomplete_sources/milestones',
    commands:
      '/qa-sandbox-35855de66959/qa-test-2024-11-18-18-09-04-eb92f269add98a52/project-with-merge-request-11646305a8b6e4e4/-/autocomplete_sources/commands?type=MergeRequest&type_id=1',
    snippets:
      '/qa-sandbox-35855de66959/qa-test-2024-11-18-18-09-04-eb92f269add98a52/project-with-merge-request-11646305a8b6e4e4/-/autocomplete_sources/snippets',
    contacts:
      '/qa-sandbox-35855de66959/qa-test-2024-11-18-18-09-04-eb92f269add98a52/project-with-merge-request-11646305a8b6e4e4/-/autocomplete_sources/contacts?type=MergeRequest&type_id=1',
    wikis:
      '/qa-sandbox-35855de66959/qa-test-2024-11-18-18-09-04-eb92f269add98a52/project-with-merge-request-11646305a8b6e4e4/-/autocomplete_sources/wikis',
  },
  supportsQuickActions: true,
  autosaveKey: 'Note/MergeRequest/159',
  markdownDocsPath: '/help/user/markdown.md',
  drawioEnabled: false,
  disabled: false,
  disableAttachments: false,
  codeSuggestionsConfig: {},
  restrictedToolBarItems: [],
};
