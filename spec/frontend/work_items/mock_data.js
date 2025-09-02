export const mockWorkItem = {
  id: 'gid://gitlab/WorkItem/1',
  iid: '1',
  title: 'Test Work Item',
  state: 'OPEN',
  description: 'Test description',
  descriptionHtml: '<p>Test description</p>',
  confidential: false,
  createdAt: '2024-01-01T00:00:00Z',
  updatedAt: '2024-01-02T00:00:00Z',
  closedAt: null,
  webUrl: 'https://gitlab.com/test-project/-/work_items/1',
  reference: '#1',
  workItemType: {
    id: 'gid://gitlab/WorkItems::Type/1',
    name: 'Issue',
    iconName: 'issue-type-issue',
    __typename: 'WorkItemType',
  },
  userPermissions: {
    deleteWorkItem: true,
    updateWorkItem: true,
    __typename: 'WorkItemPermissions',
  },
  author: {
    id: 'gid://gitlab/User/1',
    name: 'John Doe',
    username: 'john.doe',
    avatarUrl: 'https://gitlab.com/avatar.jpg',
    webUrl: 'https://gitlab.com/john.doe',
    __typename: 'UserCore',
  },
  assignees: {
    nodes: [
      {
        id: 'gid://gitlab/User/2',
        name: 'Jane Smith',
        username: 'jane.smith',
        avatarUrl: 'https://gitlab.com/avatar2.jpg',
        webUrl: 'https://gitlab.com/jane.smith',
        __typename: 'UserCore',
      },
    ],
    __typename: 'UserCoreConnection',
  },
  labels: {
    nodes: [
      {
        id: 'gid://gitlab/Label/1',
        title: 'bug',
        description: 'Bug label',
        color: '#FF0000',
        textColor: '#FFFFFF',
        __typename: 'Label',
      },
      {
        id: 'gid://gitlab/Label/2',
        title: 'critical',
        description: 'Critical priority',
        color: '#FF6600',
        textColor: '#FFFFFF',
        __typename: 'Label',
      },
    ],
    __typename: 'LabelConnection',
  },
  milestone: {
    id: 'gid://gitlab/Milestone/1',
    title: 'v1.0',
    description: 'Version 1.0 release',
    state: 'active',
    dueDate: '2024-06-30',
    startDate: '2024-01-01',
    webPath: '/milestones/1',
    __typename: 'Milestone',
  },
  widgets: [
    {
      type: 'DESCRIPTION',
      description: 'Test description',
      descriptionHtml: '<p>Test description</p>',
      __typename: 'WorkItemWidgetDescription',
    },
    {
      type: 'HIERARCHY',
      parent: null,
      children: {
        nodes: [],
        __typename: 'WorkItemConnection',
      },
      __typename: 'WorkItemWidgetHierarchy',
    },
    {
      type: 'ASSIGNEES',
      assignees: {
        nodes: [
          {
            id: 'gid://gitlab/User/2',
            name: 'Jane Smith',
            username: 'jane.smith',
            __typename: 'UserCore',
          },
        ],
        __typename: 'UserCoreConnection',
      },
      __typename: 'WorkItemWidgetAssignees',
    },
    {
      type: 'LABELS',
      labels: {
        nodes: [
          {
            id: 'gid://gitlab/Label/1',
            title: 'bug',
            __typename: 'Label',
          },
        ],
        __typename: 'LabelConnection',
      },
      __typename: 'WorkItemWidgetLabels',
    },
    {
      type: 'START_AND_DUE_DATE',
      startDate: null,
      dueDate: '2024-06-30',
      __typename: 'WorkItemWidgetStartAndDueDate',
    },
    {
      type: 'WEIGHT',
      weight: 3,
      __typename: 'WorkItemWidgetWeight',
    },
  ],
  __typename: 'WorkItem',
};

export const generateMockWorkItems = (count = 10, overrides = {}) => {
  const items = [];
  for (let i = 1; i <= count; i++) {
    items.push({
      ...mockWorkItem,
      id: `gid://gitlab/WorkItem/${i}`,
      iid: `${i}`,
      title: `Work Item ${i}`,
      ...overrides,
    });
  }
  return items;
};

export const workItemsListResponse = {
  data: {
    workspace: {
      id: 'gid://gitlab/Project/1',
      workItems: {
        nodes: generateMockWorkItems(10),
        pageInfo: {
          hasNextPage: true,
          hasPreviousPage: false,
          startCursor: 'start',
          endCursor: 'end',
          __typename: 'PageInfo',
        },
        __typename: 'WorkItemConnection',
      },
      __typename: 'Project',
    },
  },
};

export const workItemsListEmptyResponse = {
  data: {
    workspace: {
      id: 'gid://gitlab/Project/1',
      workItems: {
        nodes: [],
        pageInfo: {
          hasNextPage: false,
          hasPreviousPage: false,
          startCursor: null,
          endCursor: null,
          __typename: 'PageInfo',
        },
        __typename: 'WorkItemConnection',
      },
      __typename: 'Project',
    },
  },
};

export const mockWorkItemWithSpecialCharacters = {
  ...mockWorkItem,
  title: 'Work Item with "quotes" and \'apostrophes\'',
  description: 'Description with special chars: @mention #123 $var <tag>',
};

export const mockWorkItemWithEmoji = {
  ...mockWorkItem,
  title: '🚀 Feature: Add new functionality 🎉',
  description: 'Fix the 🐛 bug in production',
};

export const mockWorkItemWithUnicode = {
  ...mockWorkItem,
  title: '工作项目 - العمل - рабочий элемент',
  description: 'Multi-language description: 你好, مرحبا, привет, नमस्ते',
};

export const mockUnassignedWorkItem = {
  ...mockWorkItem,
  assignees: {
    nodes: [],
    __typename: 'UserCoreConnection',
  },
};

export const mockWorkItemNoLabels = {
  ...mockWorkItem,
  labels: {
    nodes: [],
    __typename: 'LabelConnection',
  },
};

export const mockWorkItemNoMilestone = {
  ...mockWorkItem,
  milestone: null,
};

export const mockWorkItemNoDescription = {
  ...mockWorkItem,
  description: '',
  descriptionHtml: '',
  widgets: mockWorkItem.widgets.map(widget => 
    widget.type === 'DESCRIPTION' 
      ? { ...widget, description: '', descriptionHtml: '' }
      : widget
  ),
};

export const mockWorkItemNoDueDate = {
  ...mockWorkItem,
  widgets: mockWorkItem.widgets.map(widget => 
    widget.type === 'START_AND_DUE_DATE' 
      ? { ...widget, dueDate: null }
      : widget
  ),
};

export const mockCompletelyEmptyWorkItem = {
  ...mockWorkItem,
  description: '',
  descriptionHtml: '',
  assignees: {
    nodes: [],
    __typename: 'UserCoreConnection',
  },
  labels: {
    nodes: [],
    __typename: 'LabelConnection',
  },
  milestone: null,
  widgets: mockWorkItem.widgets.map(widget => {
    if (widget.type === 'DESCRIPTION') {
      return { ...widget, description: '', descriptionHtml: '' };
    }
    if (widget.type === 'ASSIGNEES') {
      return { ...widget, assignees: { nodes: [], __typename: 'UserCoreConnection' } };
    }
    if (widget.type === 'LABELS') {
      return { ...widget, labels: { nodes: [], __typename: 'LabelConnection' } };
    }
    if (widget.type === 'START_AND_DUE_DATE') {
      return { ...widget, startDate: null, dueDate: null };
    }
    if (widget.type === 'WEIGHT') {
      return { ...widget, weight: null };
    }
    return widget;
  }),
};

export const mockWorkItemTypes = [
  {
    id: 'gid://gitlab/WorkItems::Type/1',
    name: 'Issue',
    iconName: 'issue-type-issue',
    __typename: 'WorkItemType',
  },
  {
    id: 'gid://gitlab/WorkItems::Type/2',
    name: 'Epic',
    iconName: 'issue-type-epic',
    __typename: 'WorkItemType',
  },
  {
    id: 'gid://gitlab/WorkItems::Type/3',
    name: 'Task',
    iconName: 'issue-type-task',
    __typename: 'WorkItemType',
  },
  {
    id: 'gid://gitlab/WorkItems::Type/4',
    name: 'Objective',
    iconName: 'issue-type-objective',
    __typename: 'WorkItemType',
  },
  {
    id: 'gid://gitlab/WorkItems::Type/5',
    name: 'Key Result',
    iconName: 'issue-type-key-result',
    __typename: 'WorkItemType',
  },
];

export const mockLabels = [
  {
    id: 'gid://gitlab/Label/1',
    title: 'bug',
    description: 'Bug reports',
    color: '#FF0000',
    textColor: '#FFFFFF',
    __typename: 'Label',
  },
  {
    id: 'gid://gitlab/Label/2',
    title: 'feature',
    description: 'Feature requests',
    color: '#00FF00',
    textColor: '#000000',
    __typename: 'Label',
  },
  {
    id: 'gid://gitlab/Label/3',
    title: 'documentation',
    description: 'Documentation updates',
    color: '#0000FF',
    textColor: '#FFFFFF',
    __typename: 'Label',
  },
  {
    id: 'gid://gitlab/Label/4',
    title: 'critical',
    description: 'Critical priority',
    color: '#FF6600',
    textColor: '#FFFFFF',
    __typename: 'Label',
  },
  {
    id: 'gid://gitlab/Label/5',
    title: 'performance',
    description: 'Performance improvements',
    color: '#9900FF',
    textColor: '#FFFFFF',
    __typename: 'Label',
  },
];

export const mockMilestones = [
  {
    id: 'gid://gitlab/Milestone/1',
    title: 'v1.0',
    description: 'Version 1.0 release',
    state: 'active',
    dueDate: '2024-06-30',
    startDate: '2024-01-01',
    webPath: '/milestones/1',
    __typename: 'Milestone',
  },
  {
    id: 'gid://gitlab/Milestone/2',
    title: 'v2.0',
    description: 'Version 2.0 release',
    state: 'active',
    dueDate: '2024-12-31',
    startDate: '2024-07-01',
    webPath: '/milestones/2',
    __typename: 'Milestone',
  },
  {
    id: 'gid://gitlab/Milestone/3',
    title: 'Backlog',
    description: 'Items in backlog',
    state: 'active',
    dueDate: null,
    startDate: null,
    webPath: '/milestones/3',
    __typename: 'Milestone',
  },
];

export const mockUsers = [
  {
    id: 'gid://gitlab/User/1',
    name: 'John Doe',
    username: 'john.doe',
    avatarUrl: 'https://gitlab.com/avatar1.jpg',
    webUrl: 'https://gitlab.com/john.doe',
    __typename: 'UserCore',
  },
  {
    id: 'gid://gitlab/User/2',
    name: 'Jane Smith',
    username: 'jane.smith',
    avatarUrl: 'https://gitlab.com/avatar2.jpg',
    webUrl: 'https://gitlab.com/jane.smith',
    __typename: 'UserCore',
  },
  {
    id: 'gid://gitlab/User/3',
    name: 'Bob Jones',
    username: 'bob.jones',
    avatarUrl: 'https://gitlab.com/avatar3.jpg',
    webUrl: 'https://gitlab.com/bob.jones',
    __typename: 'UserCore',
  },
];

export const mockSearchFilters = {
  search: '',
  state: null,
  authorUsername: null,
  assigneeUsernames: [],
  labelNames: [],
  milestoneTitle: null,
  types: [],
  weight: null,
  confidential: null,
  createdAfter: null,
  createdBefore: null,
  updatedAfter: null,
  updatedBefore: null,
  dueDateAfter: null,
  dueDateBefore: null,
  sortBy: 'created_desc',
};

export const mockComplexSearchFilters = {
  search: 'epic AND (bug OR feature)',
  state: 'opened',
  authorUsername: 'john.doe',
  assigneeUsernames: ['jane.smith', 'bob.jones'],
  labelNames: ['bug', 'critical'],
  labelOperator: 'AND',
  milestoneTitle: 'v1.0',
  types: ['Epic', 'Task'],
  weight: 5,
  confidential: false,
  createdAfter: '2024-01-01',
  createdBefore: '2024-06-30',
  updatedAfter: '2024-03-01',
  updatedBefore: '2024-05-31',
  dueDateAfter: '2024-06-01',
  dueDateBefore: '2024-06-30',
  sortBy: 'updated_desc',
};

export const mockEmptyStateFilters = {
  search: '',
  state: null,
  authorUsername: null,
  assigneeId: 'unassigned',
  assigneeUsernames: [],
  labelNames: ['none'],
  milestoneTitle: 'none',
  types: [],
  weight: null,
  confidential: null,
  descriptionEmpty: true,
  dueDateEmpty: true,
  sortBy: 'created_desc',
};

// Error response mocks
export const mockNetworkError = new Error('Network error');

export const mockGraphQLError = {
  errors: [
    {
      message: 'GraphQL error: Field not found',
      extensions: {
        code: 'GRAPHQL_VALIDATION_FAILED',
      },
    },
  ],
};

export const mockRateLimitError = {
  errors: [
    {
      message: 'Rate limit exceeded',
      extensions: {
        code: 'RATE_LIMITED',
      },
    },
  ],
};

export const mockPermissionError = {
  errors: [
    {
      message: 'You do not have permission to view this work item',
      extensions: {
        code: 'FORBIDDEN',
      },
    },
  ],
};