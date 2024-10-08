export const todosGroupsResponse = {
  data: {
    currentUser: {
      id: 'gid://gitlab/User/1',
      __typename: 'User',
      groups: {
        nodes: [
          {
            id: 'gid://gitlab/Group/1',
            name: 'My very first group',
            fullName: 'GitLab.org / Foo Stage / My very first group',
          },
          {
            id: 'gid://gitlab/Group/2',
            name: 'A new group',
            fullName: 'GitLab.com / Foo Stage / A new group',
          },
          {
            id: 'gid://gitlab/Group/3',
            name: "Third group's the charm",
            fullName: "GitLab.org / Bar Stage / Third group's the charm",
          },
        ],
      },
    },
  },
};

export const todosProjectsResponse = {
  data: {
    projects: {
      nodes: [
        {
          id: 'gid://gitlab/Project/1',
          name: 'My very first project',
          fullPath: 'gitlab-org/foo-stage/my-very-first-group/my-very-first-project',
        },
        {
          id: 'gid://gitlab/Project/2',
          name: 'A new project',
          fullPath: 'gitlab-com/foo-stage/a-new-project',
        },
        {
          id: 'gid://gitlab/Project/3',
          name: "Third project's the charm",
          fullPath: 'gitlab-org/bar-stage/third-projects-the-charm',
        },
      ],
    },
  },
};

export const todosAuthorsResponse = [
  {
    id: 1,
    username: 'root',
    name: 'Administrator',
    state: 'active',
    locked: false,
    avatar_url: 'http://gdk.test:3000/uploads/-/system/user/avatar/1/avatar.png',
    web_url: 'http://gdk.test:3000/root',
    status_tooltip_html: null,
    show_status: true,
    availability: 'busy',
    path: '/root',
  },
  {
    id: 16,
    username: 'delorse',
    name: 'Flo Reinger',
    state: 'active',
    locked: false,
    avatar_url:
      'https://www.gravatar.com/avatar/727bd7fe0418141812bccde70233599d64c05540e9f036134d0dde53a43b6930?s=80\u0026d=identicon',
    web_url: 'http://gdk.test:3000/delorse',
    status_tooltip_html: null,
    show_status: false,
    availability: null,
    path: '/delorse',
  },
];
