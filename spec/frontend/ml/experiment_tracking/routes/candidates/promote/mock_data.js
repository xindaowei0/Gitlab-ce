export const MockModelsQueryResult = {
  data: {
    project: {
      id: 111,
      mlModels: {
        count: 2,
        nodes: [
          {
            id: 'gid://gitlab/Ml::Model/1',
            name: 'model-1',
            createdAt: '2021-08-10T09:33:54Z',
            latestVersion: {
              version: '1.0.43',
            },
          },
          {
            id: 'gid://gitlab/Ml::Model/2',
            name: 'model-2',
            createdAt: '2021-08-10T09:39:54Z',
            latestVersion: {
              version: '1.2.3',
            },
          },
        ],
      },
    },
  },
};

export const model42 = {
  id: 'gid://gitlab/Ml::Model/42',
  name: 'model-1',
  createdAt: '2021-08-10T09:42:54Z',
  latestVersion: {
    version: '1.0.42',
  },
};
