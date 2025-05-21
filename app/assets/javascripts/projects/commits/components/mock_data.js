/* eslint-disable @gitlab/require-i18n-strings */
const mockCommit = {
  data: {
    project: {
      __typename: 'Project',
      id: 'gid://gitlab/Project/3',
      repository: {
        __typename: 'Repository',
        lastCommit: {
          __typename: 'Commit',
          id: 'gid://gitlab/Commit/c6214205ec8f1bcafe3c91bda2e5fa1219df5866',
          sha: 'c6214205ec8f1bcafe3c91bda2e5fa1219df5866',
          title: "Revert \"Merge branch 'pb-ci-ruby-version-3-4-2' into 'main'\"",
          titleHtml: "Revert \"Merge branch 'pb-ci-ruby-version-3-4-2' into 'main'\"",
          descriptionHtml: '\u0026#x000A;This reverts merge request !1248',
          message:
            "Revert \"Merge branch 'pb-ci-ruby-version-3-4-2' into 'main'\"\n\nThis reverts merge request !1248",
          webPath: '/gitlab-org/gitlab-shell/-/commit/c6214205ec8f1bcafe3c91bda2e5fa1219df5866',
          authoredDate: '2025-03-07T04:32:27+00:00',
          authorName: 'Patrick Bajao',
          authorGravatar:
            'https://secure.gravatar.com/avatar/5d6ebe280312e168c9fef4762a5a890d74e8060b07217312c1bf1adb761119b9?s=80\u0026d=identicon',
          author: null,
          signature: {
            __typename: 'SshSignature',
            verificationStatus: 'UNKNOWN_KEY',
            keyFingerprintSha256: '',
          },
          pipelines: {
            __typename: 'PipelineConnection',
            edges: [],
          },
        },
      },
    },
  },
};

export const mockCommits = Array(20)
  .fill()
  .map((_, index) => ({
    ...mockCommit.data.project.repository.lastCommit,
    id: `${mockCommit.data.project.repository.lastCommit.id}-${index}`, // Make IDs unique
    sha: `${mockCommit.data.project.repository.lastCommit.sha.substring(0, 8)}${index}`, // Make SHAs unique
  }));

export const mockDataset = {
  ref: 'main',
  refType: 'heads',
  projectId: '3',
  projectPath: 'gitlab-org/gitlab-shell',
  currentPath: '.gitlab-ci.yml',
  sortOptions: [
    {
      id: 1,
      title: 'Created date',
      sortDirection: { ascending: 'CREATED_DATE_ASC', descending: 'CREATED_DATE_DESC' },
    },
  ],
};

export const mockCrumbs = [
  {
    text: 'gitlab-shell',
    href: '/gitlab-org/gitlab-shell/-/tree/main',
    path: '/',
    to: '/-/tree/main',
  },
  {
    text: '.gitlab-ci.yml',
    href: '/gitlab-org/gitlab-shell/-/blob/main/.gitlab-ci.yml',
    path: '.gitlab-ci.yml',
    to: '/-/blob/main/.gitlab-ci.yml',
  },
];

export const mockTokens = [
  {
    type: 'author',
    title: 'Author',
    icon: 'pencil',
    dataType: 'user',
    defaultUsers: [],
    operators: [
      { value: '=', description: 'is' },
      { value: '!=', description: 'is not one of' },
      { value: '||', description: 'is one of' },
    ],
    fullPath: 'gitlab-org/gitlab-shell',
    isProject: true,
    recentSuggestionsStorageKey: 'gitlab-org/gitlab-shell-commits-recent-tokens-author',
    preloadedUsers: [
      {
        id: 'gid://gitlab/User/1',
        name: 'Administrator',
        username: 'root',
        avatar_url:
          'https://secure.gravatar.com/avatar/7272d4da0ca779e0ca6fdb7fdc7a17b232462e054839e1060934d03f6ded8609?s=80&d=identicon',
      },
    ],
    multiSelect: true,
  },
];
