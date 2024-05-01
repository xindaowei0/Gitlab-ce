export const exclusionsMock = [
  { id: 1, name: 'foo', type: 'project', icon: 'project', avatarUrl: 'foo.png' },
  { id: 2, name: 'bar', type: 'project', icon: 'project', avatarUrl: 'bar.png' },
];

export const fetchExclusionsResponse = {
  data: {
    integrationExclusions: {
      nodes: [
        {
          project: {
            name: 'foo',
            avatarUrl: 'foo.png',
            id: 'gid://gitlab/Project/1',
          },
        },
        {
          project: {
            name: 'bar',
            avatarUrl: 'bar.png',
            id: 'gid://gitlab/Project/2',
          },
        },
      ],
      pageInfo: {},
    },
  },
};

export const createExclusionMutationResponse = {
  data: {
    integrationExclusionCreate: {
      exclusions: {
        nodes: [
          {
            project: {
              id: 'gid://gitlab/Project/97',
              name: 'approval-rules-25096c16cef9687d',
            },
          },
        ],
      },
      errors: [],
    },
  },
};

export const deleteExclusionMutationResponse = {
  data: {
    integrationExclusionDelete: {
      exclusion: {
        project: {
          name: 'approval-rules-25096c16cef9687d',
        },
      },
      errors: [],
    },
  },
};
