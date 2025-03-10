import { graphqlCandidates, graphqlPageInfo } from 'jest/ml/model_registry/graphql_mock_data';

export const experimentCandidatesQuery = (candidates = graphqlCandidates) => ({
  data: {
    mlExperiment: {
      id: 'gid://gitlab/Ml::Experiment/1',
      candidates: {
        count: candidates.length,
        nodes: candidates,
        pageInfo: graphqlPageInfo,
        __typename: 'MlCandidateConnection',
      },
      __typename: 'MlExperimentType',
    },
  },
});

export const emptyCandidateQuery = {
  data: {
    mlExperiment: {
      id: 'gid://gitlab/Ml::Experiment/1',
      candidates: {
        count: 0,
        nodes: [],
        creator: {},
        pageInfo: {
          hasNextPage: false,
          hasPreviousPage: false,
          endCursor: 'endCursor',
          startCursor: 'startCursor',
        },
        __typename: 'MlCandidateConnection',
      },
      __typename: 'MlExperimentType',
    },
  },
};

export const experiments = [
  {
    nameColumn: {
      name: 'First Experiment',
      path: '/path/to/experiment/1',
    },
    candidateCountColumn: 10,
    creatorColumn: {
      name: 'Test User',
      webUrl: '/user/test',
      avatarUrl: '/avatar/test',
      iid: '1',
    },
    lastActivityColumn: '2023-03-10T12:00:00Z',
  },
  {
    nameColumn: {
      name: 'Second Experiment',
      path: '/path/to/experiment/2',
    },
    candidateCountColumn: 5,
    creatorColumn: null,
    lastActivityColumn: '2023-03-09T10:30:00Z',
  },
];
