import {
  SOURCE_TYPES,
  IMPORT_HISTORY_TABLE_STATUS,
} from '~/vue_shared/components/import_history_table/constants';

const sixMonthsAgo = () => new Date(new Date().getTime() - 190 * 24 * 60 * 60 * 1000);
const oneMonthAgo = () => new Date(new Date().getTime() - 31 * 24 * 60 * 60 * 1000);
const fiveMinutesAgo = () => new Date(new Date().getTime() - 5 * 60 * 1000);
const inFiveHours = () => new Date(new Date().getTime() + 6 * 60 * 60 * 1000);

export const basicItems = [
  // a project imported from GitHub
  {
    source: {
      type: SOURCE_TYPES.project,
      url: 'https://github.com/name/project.git',
    },
    destination: {
      type: SOURCE_TYPES.project,
      path: 'my-group/project',
      avatarProps: {},
    },
    status: IMPORT_HISTORY_TABLE_STATUS.unstarted,
    startDate: inFiveHours(),
  },
  // A group imported from GitLab
  {
    source: {
      type: SOURCE_TYPES.group,
      url: 'https://another.gitlab.com/groupname',
    },
    destination: {
      type: SOURCE_TYPES.group,
      path: 'groupname',
      avatarProps: {},
      subgroups: 2,
      projects: 12,
    },
    status: IMPORT_HISTORY_TABLE_STATUS.inProgress,
    startDate: fiveMinutesAgo(),
    userAvatarProps: {
      src: '',
      entity_name: 'User',
      label: 'User',
    },
    nestedRow: {
      source: {
        type: SOURCE_TYPES.project,
        url: 'https://github.com/name/project.git',
      },
      destination: {
        type: SOURCE_TYPES.project,
        path: 'my-group/project',
        avatarProps: {},
      },
      status: IMPORT_HISTORY_TABLE_STATUS.inProgress,
      startDate: fiveMinutesAgo(),
      relations: [
        {
          name: 'Uploads',
          status: 'inProgress',
          completedItems: 10,
          totalItems: 12,
        },
        {
          name: 'Group',
          status: 'complete',
          completedItems: 1,
          totalItems: 1,
        },
        {
          name: 'Design',
          status: 'failed',
        },
      ],
    },
  },
  // A project imported from a file
  {
    source: {
      type: SOURCE_TYPES.file,
      fileName: 'some-filename2.gz',
    },
    destination: {
      type: SOURCE_TYPES.project,
      path: 'my-group/project2',
      avatarProps: {},
    },
    status: IMPORT_HISTORY_TABLE_STATUS.complete,
    startDate: oneMonthAgo(),
    relations: [
      {
        name: 'Uploads',
        status: 'complete',
        completedItems: 3,
        totalItems: 3,
      },
      {
        name: 'Auto DevOps',
        status: 'complete',
        completedItems: 3,
        totalItems: 3,
      },
      {
        name: 'Container expiration policy',
        status: 'complete',
        completedItems: 3,
        totalItems: 3,
      },
      {
        name: 'Design',
        status: 'complete',
        completedItems: 3,
        totalItems: 3,
      },
      {
        name: 'Group',
        status: 'complete',
        completedItems: 3,
        totalItems: 3,
      },
      {
        name: 'Project feature',
        status: 'complete',
        completedItems: 3,
        totalItems: 3,
      },
      {
        name: 'Protected branch',
        status: 'complete',
        completedItems: 3,
        totalItems: 3,
      },
      {
        name: 'Push rule',
        status: 'complete',
        completedItems: 3,
        totalItems: 3,
      },
      {
        name: 'Repository',
        status: 'complete',
        completedItems: 3,
        totalItems: 3,
      },
      {
        name: 'Service desk',
        status: 'complete',
        completedItems: 3,
        totalItems: 3,
      },
    ],
  },
  // A project imported from a file that errored out
  {
    source: {
      type: SOURCE_TYPES.file,
      fileName: 'some-filename.gz',
    },
    destination: {
      type: SOURCE_TYPES.project,
      path: 'my-group/project-3',
      avatarProps: {},
    },
    status: IMPORT_HISTORY_TABLE_STATUS.failed,
    startDate: sixMonthsAgo(),
    relations: [],
    errors: [
      {
        message: `At this point, we don't know what's happened and how to fix it. But you can try to troubleshoot it with documentation.`,
        link: {
          // eslint-disable-next-line no-restricted-syntax
          url: 'http://docs.gitlab.com/ee/user/project/import/import_file.html',
          text: 'Learn more',
        },
        raw: `undefined method \`new_pos\` for nil:NilClass
    Gitlab::Git.diff line code(file path, diff line, new pos, diff_line.old_pos)`,
      },
    ],
  },
];

export const basic = {
  items: basicItems,
  selectable: false,
};
