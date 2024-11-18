import NotesSystemNote from './system_note.vue';

export default {
  component: NotesSystemNote,
  title: 'vue_shared/components/notes/system_note',
};

const Template = (args, { argTypes }) => ({
  components: { NotesSystemNote },

  provide: {
    glFeatures: 'glFeatures',
  },
  props: Object.keys(argTypes),
  template: '<NotesSystemNote v-bind="$props" />',
});

export const Default = Template.bind({});
Default.args = {
  note: {
    id: '1393',
    type: null,
    attachment: null,
    author: {
      id: 1,
      username: 'root',
      name: 'Administrator',
      state: 'active',
      locked: false,
      avatar_url:
        'https://www.gravatar.com/avatar/7a587c72484174192edf9851024cc4f9c3e966ff0ce6e01b96a26e0791a68452?s=80&d=identicon',
      status_tooltip_html: null,
      show_status: false,
      availability: null,
      path: '/root',
      bot: false,
      user_type: 'human',
    },
    created_at: '2024-11-18T17:12:10.038Z',
    updated_at: '2024-11-18T17:12:10.046Z',
    system: true,
    noteable_id: 159,
    noteable_type: 'MergeRequest',
    project_id: 178,
    resolvable: false,
    confidential: false,
    internal: false,
    imported: false,
    imported_from: 'none',
    noteable_iid: 1,
    commands_changes: {},
    external_author: null,
    note: 'added 2 commits\n\n<ul><li>116d94ee - 1 commit from branch <code>main</code></li><li>190c1f6c - This is a test commit</li></ul>\n\n[Compare with previous version](/qa-sandbox-35855de66959/qa-test-2024-11-18-18-09-04-eb92f269add98a52/project-with-merge-request-11646305a8b6e4e4/-/merge_requests/1/diffs?diff_id=185&start_sha=d74569927339facb9bdd0be4eb493f6103384167)',
    note_html:
      '<p data-sourcepos="1:1-1:15" dir="auto">added 2 commits</p>\n<ul dir="auto">\n<li>\n<a href="/qa-sandbox-35855de66959/qa-test-2024-11-18-18-09-04-eb92f269add98a52/project-with-merge-request-11646305a8b6e4e4/-/commit/116d94ee7f2cbce51df244cc9c7160452c427868" data-reference-type="commit" data-original="116d94ee" data-link="false" data-link-reference="false" data-commit="116d94ee7f2cbce51df244cc9c7160452c427868" data-project="178" data-container="body" data-placement="top" title="QA Test - Commit message" class="gfm gfm-commit has-tooltip">116d94ee</a> - 1 commit from branch <code>main</code>\n</li>\n<li>\n<a href="/qa-sandbox-35855de66959/qa-test-2024-11-18-18-09-04-eb92f269add98a52/project-with-merge-request-11646305a8b6e4e4/-/merge_requests/1/diffs?commit_id=190c1f6c11044384da2d4c435be836bc81e64089" data-reference-type="commit" data-original="190c1f6c" data-link="false" data-link-reference="false" data-commit="190c1f6c11044384da2d4c435be836bc81e64089" data-project="178" data-container="body" data-placement="top" title="This is a test commit" class="gfm gfm-commit has-tooltip">190c1f6c</a> - This is a test commit</li>\n</ul>\n<p data-sourcepos="5:1-5:234" dir="auto"><a data-sourcepos="5:1-5:234" href="/qa-sandbox-35855de66959/qa-test-2024-11-18-18-09-04-eb92f269add98a52/project-with-merge-request-11646305a8b6e4e4/-/merge_requests/1/diffs?diff_id=185&amp;start_sha=d74569927339facb9bdd0be4eb493f6103384167">Compare with previous version</a></p>',
    current_user: {
      can_edit: false,
      can_award_emoji: true,
      can_resolve: false,
      can_resolve_discussion: false,
    },
    suggestions: [],
    resolved: false,
    resolved_by: null,
    resolved_by_push: false,
    system_note_icon_name: 'commit',
    is_noteable_author: true,
    discussion_id: '95584211002f84b01f3c4922ce8c20d4fa4c676f',
    emoji_awardable: false,
    report_abuse_path: '/-/abuse_reports/add_category',
    noteable_note_url:
      'http://127.0.0.1:3000/qa-sandbox-35855de66959/qa-test-2024-11-18-18-09-04-eb92f269add98a52/project-with-merge-request-11646305a8b6e4e4/-/merge_requests/1#note_1393',
    cached_markdown_version: 2162688,
    description_version_id: null,
    can_delete_description_version: true,
    description_version_deleted: null,
    human_access: 'Owner',
    is_contributor: false,
    project_name: 'project-with-merge-request-11646305a8b6e4e4',
    path: '/qa-sandbox-35855de66959/qa-test-2024-11-18-18-09-04-eb92f269add98a52/project-with-merge-request-11646305a8b6e4e4/notes/1393',
  },
};
