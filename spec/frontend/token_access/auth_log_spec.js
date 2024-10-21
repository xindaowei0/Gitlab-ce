import createMockApollo from 'helpers/mock_apollo_helper';
import { shallowMountExtended } from 'helpers/vue_test_utils_helper';
import waitForPromises from 'helpers/wait_for_promises';
import AuthLog from '~/token_access/components/auth_log.vue';
import getAuthLogsQuery from '~/token_access/graphql/queries/get_auth_logs.query.graphql'; // TODO: Change this when the query is available
import CrudComponent from '~/vue_shared/components/crud_component.vue';
import { mockPermissionsQueryResponse } from './mock_data';

jest.mock('~/alert');

describe('Job Token Authentication logs', () => {
  let wrapper;
  const projectFullPath = 'gitlab-org/gitlab';
  const mockQuery = jest.fn();

  const findCrudComponent = () => wrapper.findComponent(CrudComponent);

  const createComponent = () => {
    const handlers = [[getAuthLogsQuery, mockQuery]];

    wrapper = shallowMountExtended(AuthLog, {
      provide: {
        projectFullPath,
      },
      apolloProvider: createMockApollo(handlers),
    });
  };

  beforeEach(() => {
    mockQuery.mockResolvedValue(mockPermissionsQueryResponse());
  });

  describe('when queries are succesful', () => {
    beforeEach(async () => {
      createComponent();
      await waitForPromises();
    });

    it('renders an alert message', () => {
      expect(findCrudComponent().exists()).toBe(true);
    });
  });
});
