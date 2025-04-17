import MockAdapter from 'axios-mock-adapter';
import testAction from 'helpers/vuex_action_helper';
import * as actions from '~/super_sidebar/components/global_search/store/actions';
import * as types from '~/super_sidebar/components/global_search/store/mutation_types';
import initState from '~/super_sidebar/components/global_search/store/state';
import axios from '~/lib/utils/axios_utils';
import { HTTP_STATUS_INTERNAL_SERVER_ERROR, HTTP_STATUS_OK } from '~/lib/utils/http_status';
// bin/rspec spec/frontend/fixtures/search_autocomplete.rb
import mockAutocompleteOptions from 'test_fixtures/search_autocomplete/autocomplete.json';
import {
  MOCK_SEARCH,
  MOCK_AUTOCOMPLETE_PATH,
  MOCK_PROJECT,
  MOCK_SEARCH_CONTEXT,
  MOCK_SEARCH_PATH,
  MOCK_MR_PATH,
  MOCK_ISSUE_PATH,
} from '../mock_data';

const autocompleteResults = [
  {
    category: 'Groups',
    id: 1,
    value: 'MockGroup1',
    label: 'MockGroup1',
    url: '/mockgroup1',
    avatar_url: '',
  },
  {
    category: 'Projects',
    id: 1,
    value: 'MockProject1',
    label: 'MockGroup1 / MockProject1',
    url: '/mockgroup1/mockproject1',
    avatar_url: '',
  },
  {
    category: 'Projects',
    id: 2,
    value: 'MockProject2',
    label: 'MockGroup1 / MockProject2',
    url: '/mockgroup1/mockproject2',
    avatar_url: '',
  },
  {
    category: 'Users',
    id: 2,
    label: 'mock_user_a',
    url: '/mock_user_a',
    value: 'Sidney Jones2',
    avatar_url:
      'https://www.gravatar.com/avatar/6dbc6cbc2beab4e357f8a479c870de0f3f80ac18237dd1dd6295771efe0fb2ac?s=80&d=identicon',
  },
  {
    category: 'Users',
    id: 3,
    label: 'mock_user_b',
    url: '/mock_user_b',
    value: 'Sidney Jones3',
    avatar_url:
      'https://www.gravatar.com/avatar/af7a1ff1d96b39d9db8cdcac4f6159dabf5118f0e39fac4795acf1f394ce3ef7?s=80&d=identicon',
  },
  {
    category: 'Users',
    id: 4,
    label: 'mock_user_c',
    url: '/mock_user_c',
    value: 'Sidney Jones4',
    avatar_url:
      'https://www.gravatar.com/avatar/b6d7cc43059699df3b6a3e80ada4a4c3af6f18bb236c38165371b31bf1290556?s=80&d=identicon',
  },
  {
    category: 'Users',
    id: 5,
    label: 'mock_user_d',
    url: '/mock_user_d',
    value: 'Sidney Jones5',
    avatar_url:
      'https://www.gravatar.com/avatar/44ea2c04b290d985fff4bdc86f621721f1c9181071830582ebe8447e8156a1b1?s=80&d=identicon',
  },
  { category: 'Help', label: 'API Help', url: '/help/api/_index.md' },
  { category: 'Help', label: 'Markdown Help', url: '/help/user/markdown.md' },
  { category: 'Help', label: 'Permissions Help', url: '/help/user/permissions.md' },
  { category: 'Help', label: 'Public Access Help', url: '/help/user/public_access.md' },
  { category: 'Help', label: 'Rake Tasks Help', url: '/help/raketasks/_index.md' },
  { category: 'Help', label: 'SSH Keys Help', url: '/help/user/ssh.md' },
  {
    category: 'Help',
    label: 'System hooks help',
    url: '/help/administration/system_hooks.md',
  },
  {
    category: 'Help',
    label: 'Webhooks help',
    url: '/help/user/project/integrations/webhooks.md',
  },
];

describe('Global Search Store Actions', () => {
  let state;
  let mock;

  const createState = (initialState) =>
    initState({
      searchPath: MOCK_SEARCH_PATH,
      issuesPath: MOCK_ISSUE_PATH,
      mrPath: MOCK_MR_PATH,
      autocompletePath: MOCK_AUTOCOMPLETE_PATH,
      searchContext: MOCK_SEARCH_CONTEXT,
      ...initialState,
    });

  afterEach(() => {
    state = null;
    mock.restore();
  });

  describe.each`
    axiosMock                                                                  | type         | expectedMutations
    ${{ method: 'onGet', code: HTTP_STATUS_OK, res: mockAutocompleteOptions }} | ${'success'} | ${[{ type: types.REQUEST_AUTOCOMPLETE }, { type: types.RECEIVE_AUTOCOMPLETE_SUCCESS, payload: autocompleteResults }, { type: types.RECEIVE_AUTOCOMPLETE_SUCCESS, payload: autocompleteResults }]}
    ${{ method: 'onGet', code: HTTP_STATUS_INTERNAL_SERVER_ERROR, res: null }} | ${'error'}   | ${[{ type: types.REQUEST_AUTOCOMPLETE }, { type: types.RECEIVE_AUTOCOMPLETE_ERROR }, { type: types.RECEIVE_AUTOCOMPLETE_ERROR }]}
  `('fetchAutocompleteOptions', ({ axiosMock, type, expectedMutations }) => {
    describe(`on ${type}`, () => {
      beforeEach(() => {
        state = createState({});
        mock = new MockAdapter(axios);
        mock[axiosMock.method]().reply(axiosMock.code, axiosMock.res);
      });
      it(`should dispatch the correct mutations`, () => {
        return testAction({
          action: actions.fetchAutocompleteOptions,
          state,
          expectedMutations,
        });
      });
    });
  });

  describe.each`
    project         | ref                | fetchType    | expectedPath
    ${null}         | ${null}            | ${null}      | ${`${MOCK_AUTOCOMPLETE_PATH}?term=${MOCK_SEARCH}`}
    ${MOCK_PROJECT} | ${null}            | ${'generic'} | ${`${MOCK_AUTOCOMPLETE_PATH}?term=${MOCK_SEARCH}&project_id=${MOCK_PROJECT.id}&filter=generic`}
    ${null}         | ${MOCK_PROJECT.id} | ${'generic'} | ${`${MOCK_AUTOCOMPLETE_PATH}?term=${MOCK_SEARCH}&project_ref=${MOCK_PROJECT.id}&filter=generic`}
    ${MOCK_PROJECT} | ${MOCK_PROJECT.id} | ${'search'}  | ${`${MOCK_AUTOCOMPLETE_PATH}?term=${MOCK_SEARCH}&project_id=${MOCK_PROJECT.id}&project_ref=${MOCK_PROJECT.id}&filter=search`}
  `('autocompleteQuery', ({ project, ref, fetchType, expectedPath }) => {
    describe(`when project is ${project?.name} and project ref is ${ref}`, () => {
      beforeEach(() => {
        state = createState({
          search: MOCK_SEARCH,
          searchContext: {
            project,
            ref,
          },
        });
      });

      it(`should return ${expectedPath}`, () => {
        expect(actions.autocompleteQuery({ state, fetchType })).toBe(expectedPath);
      });
    });
  });

  describe('clearAutocomplete', () => {
    beforeEach(() => {
      state = createState({});
    });

    it('calls the CLEAR_AUTOCOMPLETE mutation', () => {
      return testAction({
        action: actions.clearAutocomplete,
        state,
        expectedMutations: [{ type: types.CLEAR_AUTOCOMPLETE }],
      });
    });
  });

  describe('setSearch', () => {
    beforeEach(() => {
      state = createState({});
    });

    it('calls the SET_SEARCH mutation', () => {
      return testAction({
        action: actions.setSearch,
        payload: MOCK_SEARCH,
        state,
        expectedMutations: [{ type: types.SET_SEARCH, payload: MOCK_SEARCH }],
      });
    });
  });
  describe('setCommand', () => {
    beforeEach(() => {
      state = createState({});
    });

    it('calls the SET_COMMAND mutation', () => {
      return testAction({
        action: actions.setCommand,
        payload: '>',
        state,
        expectedMutations: [{ type: types.SET_COMMAND, payload: '>' }],
      });
    });
  });
});
