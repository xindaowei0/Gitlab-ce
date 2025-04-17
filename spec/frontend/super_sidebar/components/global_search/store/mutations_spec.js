import * as types from '~/super_sidebar/components/global_search/store/mutation_types';
import mutations from '~/super_sidebar/components/global_search/store/mutations';
import createState from '~/super_sidebar/components/global_search/store/state';
// bin/rspec spec/frontend/fixtures/search_autocomplete.rb
import mockAutocompleteOptions from 'test_fixtures/search_autocomplete/autocomplete.json';
import { MOCK_SEARCH } from '../mock_data';

describe('Header Search Store Mutations', () => {
  let state;

  beforeEach(() => {
    state = createState({});
  });

  describe('REQUEST_AUTOCOMPLETE', () => {
    it('sets loading to true and empties autocompleteOptions array', () => {
      mutations[types.REQUEST_AUTOCOMPLETE](state);

      expect(state.loading).toBe(true);
      expect(state.autocompleteOptions).toStrictEqual([]);
      expect(state.autocompleteError).toBe(false);
    });
  });

  describe('RECEIVE_AUTOCOMPLETE_SUCCESS', () => {
    it('sets loading to false and then formats and sets the autocompleteOptions array', () => {
      mutations[types.RECEIVE_AUTOCOMPLETE_SUCCESS](state, mockAutocompleteOptions);

      expect(state.loading).toBe(false);
      expect(state.autocompleteOptions).toEqual([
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
      ]);
      expect(state.autocompleteError).toBe(false);
    });
  });

  describe('RECEIVE_AUTOCOMPLETE_ERROR', () => {
    it('sets loading to false and empties autocompleteOptions array', () => {
      mutations[types.RECEIVE_AUTOCOMPLETE_ERROR](state);

      expect(state.loading).toBe(false);
      expect(state.autocompleteOptions).toStrictEqual([]);
      expect(state.autocompleteError).toBe(true);
    });
  });

  describe('CLEAR_AUTOCOMPLETE', () => {
    it('empties autocompleteOptions array', () => {
      mutations[types.CLEAR_AUTOCOMPLETE](state);

      expect(state.autocompleteOptions).toStrictEqual([]);
      expect(state.autocompleteError).toBe(false);
    });
  });

  describe('SET_SEARCH', () => {
    it('sets search to value', () => {
      mutations[types.SET_SEARCH](state, MOCK_SEARCH);

      expect(state.search).toBe(MOCK_SEARCH);
    });
  });

  describe('SET_COMMAND', () => {
    it('sets search to value', () => {
      mutations[types.SET_COMMAND](state, '>');

      expect(state.commandChar).toBe('>');
    });
  });
});
