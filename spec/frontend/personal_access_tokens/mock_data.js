export const mockGranularScope = {
  access: 'PERSONAL_PROJECTS',
  namespace: {
    id: 'gid://gitlab/Group/1',
    fullName: 'My Group',
    fullPath: 'my-group',
    webUrl: 'https://gitlab.com/groups/my-group',
    avatarUrl: '/avatar.png',
  },
  permissions: [
    { resource: 'project', action: 'read' },
    { resource: 'project', action: 'write' },
    { resource: 'group', action: 'admin' },
  ],
  __typename: 'AccessTokenGranularScope',
};

export const mockLegacyScope = { value: 'api', __typename: 'AccessTokenLegacyScope' };

export const mockTokens = [
  {
    id: 'gid://gitlab/PersonalAccessToken/1',
    name: 'Token 1',
    description: 'Test token 1',
    active: true,
    revoked: false,
    expiresAt: '2025-12-31',
    lastUsedAt: '2025-11-01T10:00:00Z',
    createdAt: '2025-11-01T10:00:00Z',
    granular: true,
    scopes: [mockGranularScope],
  },
  {
    id: 'gid://gitlab/PersonalAccessToken/2',
    name: 'Token 2',
    description: null,
    active: false,
    revoked: true,
    expiresAt: null,
    lastUsedAt: null,
    createdAt: '2025-02-01',
    granular: false,
    scopes: [mockLegacyScope],
  },
];

export const mockPageInfo = {
  hasNextPage: true,
  hasPreviousPage: false,
  startCursor: 'eyJpZCI6IjUxIn0',
  endCursor: 'eyJpZCI6IjM1In0',
  __typename: 'PageInfo',
};

export const mockQueryResponse = {
  data: {
    user: {
      id: 'gid://gitlab/User/123',
      personalAccessTokens: {
        nodes: mockTokens,
        pageInfo: mockPageInfo,
      },
    },
  },
};
