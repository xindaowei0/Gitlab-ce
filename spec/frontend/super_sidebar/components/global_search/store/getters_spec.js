import * as getters from '~/super_sidebar/components/global_search/store/getters';
import initState from '~/super_sidebar/components/global_search/store/state';
// bin/rspec spec/frontend/fixtures/search_autocomplete.rb
import mockAutocompleteOptions from 'test_fixtures/search_autocomplete/autocomplete.json';
import { sprintf } from '~/locale';
import {
  MOCK_USERNAME,
  MOCK_SEARCH_PATH,
  MOCK_ISSUE_PATH,
  MOCK_MR_PATH,
  MOCK_AUTOCOMPLETE_PATH,
  MOCK_SEARCH_CONTEXT,
  MOCK_GROUP_SEARCH_CONTEXT,
  MOCK_PROJECT_SEARCH_CONTEXT,
  MOCK_DEFAULT_SEARCH_OPTIONS,
  MOCK_SCOPED_SEARCH_OPTIONS,
  MOCK_SCOPED_SEARCH_GROUP,
  MOCK_PROJECT,
  MOCK_GROUP,
  MOCK_ALL_PATH,
  MOCK_SEARCH,
  MOCK_GROUPED_AUTOCOMPLETE_OPTIONS,
  MOCK_SORTED_AUTOCOMPLETE_OPTIONS,
  MOCK_SCOPED_SEARCH_OPTIONS_DEF,
  MOCK_DASHBOARD_FLAG_ENABLED_SEARCH_OPTIONS,
} from '../mock_data';

const mockGroupedAutocompleteOptions = [
  {
    name: 'Groups',
    items: [
      {
        id: 1,
        category: 'Groups',
        value: 'MockGroup1',
        label: 'MockGroup1',
        text: 'MockGroup1',
        href: '/mockgroup1',
        avatar_url: '',
        avatar_size: 32,
        namespace: 'MockGroup1',
        entity_id: 1,
        entity_name: 'MockGroup1',
        extraAttrs: {
          'data-track-action': 'click_command_palette_item',
          'data-track-label': 'groups',
        },
      },
    ],
  },
  {
    name: 'Projects',
    items: [
      {
        id: 1,
        category: 'Projects',
        value: 'MockProject1',
        label: 'MockGroup1 / MockProject1',
        text: 'MockProject1',
        href: '/mockgroup1/mockproject1',
        avatar_url: '',
        avatar_size: 32,
        namespace: 'MockGroup1 / MockProject1',
        entity_id: 1,
        entity_name: 'MockProject1',
        extraAttrs: {
          'data-track-action': 'click_command_palette_item',
          'data-track-label': 'projects',
        },
      },
      {
        id: 2,
        category: 'Projects',
        value: 'MockProject2',
        label: 'MockGroup1 / MockProject2',
        text: 'MockProject2',
        href: '/mockgroup1/mockproject2',
        avatar_url: '',
        avatar_size: 32,
        namespace: 'MockGroup1 / MockProject2',
        entity_id: 2,
        entity_name: 'MockProject2',
        extraAttrs: {
          'data-track-action': 'click_command_palette_item',
          'data-track-label': 'projects',
        },
      },
    ],
  },
  {
    name: 'Users',
    items: [
      {
        id: 2,
        category: 'Users',
        value: 'Sidney Jones2',
        label: 'mock_user_a',
        text: 'Sidney Jones2',
        href: '/mock_user_a',
        avatar_url:
          'https://www.gravatar.com/avatar/6dbc6cbc2beab4e357f8a479c870de0f3f80ac18237dd1dd6295771efe0fb2ac?s=80&d=identicon',
        avatar_size: 16,
        namespace: 'mock_user_a',
        entity_id: 2,
        entity_name: 'mock_user_a',
        extraAttrs: {
          'data-track-action': 'click_command_palette_item',
          'data-track-label': 'users',
        },
      },
      {
        id: 3,
        category: 'Users',
        value: 'Sidney Jones3',
        label: 'mock_user_b',
        text: 'Sidney Jones3',
        href: '/mock_user_b',
        avatar_url:
          'https://www.gravatar.com/avatar/af7a1ff1d96b39d9db8cdcac4f6159dabf5118f0e39fac4795acf1f394ce3ef7?s=80&d=identicon',
        avatar_size: 16,
        namespace: 'mock_user_b',
        entity_id: 3,
        entity_name: 'mock_user_b',
        extraAttrs: {
          'data-track-action': 'click_command_palette_item',
          'data-track-label': 'users',
        },
      },
      {
        id: 4,
        category: 'Users',
        value: 'Sidney Jones4',
        label: 'mock_user_c',
        text: 'Sidney Jones4',
        href: '/mock_user_c',
        avatar_url:
          'https://www.gravatar.com/avatar/b6d7cc43059699df3b6a3e80ada4a4c3af6f18bb236c38165371b31bf1290556?s=80&d=identicon',
        avatar_size: 16,
        namespace: 'mock_user_c',
        entity_id: 4,
        entity_name: 'mock_user_c',
        extraAttrs: {
          'data-track-action': 'click_command_palette_item',
          'data-track-label': 'users',
        },
      },
      {
        id: 5,
        category: 'Users',
        value: 'Sidney Jones5',
        label: 'mock_user_d',
        text: 'Sidney Jones5',
        href: '/mock_user_d',
        avatar_url:
          'https://www.gravatar.com/avatar/44ea2c04b290d985fff4bdc86f621721f1c9181071830582ebe8447e8156a1b1?s=80&d=identicon',
        avatar_size: 16,
        namespace: 'mock_user_d',
        entity_id: 5,
        entity_name: 'mock_user_d',
        extraAttrs: {
          'data-track-action': 'click_command_palette_item',
          'data-track-label': 'users',
        },
      },
    ],
  },
  {
    name: 'Help',
    items: [
      {
        category: 'Help',
        label: 'API Help',
        text: 'API Help',
        href: '/help/api/_index.md',
        avatar_size: 16,
        entity_name: 'API Help',
        extraAttrs: {
          'data-track-action': 'click_command_palette_item',
          'data-track-label': 'help',
        },
      },
    ],
  },
];

describe('Global Search Store Getters', () => {
  let state;

  const createState = (initialState) => {
    state = initState({
      searchPath: MOCK_SEARCH_PATH,
      issuesPath: MOCK_ISSUE_PATH,
      mrPath: MOCK_MR_PATH,
      autocompletePath: MOCK_AUTOCOMPLETE_PATH,
      searchContext: MOCK_SEARCH_CONTEXT,
      ...initialState,
    });
  };

  afterEach(() => {
    state = null;
  });

  describe.each`
    group         | project         | scope       | forSnippets | codeSearch | ref              | expectedPath
    ${null}       | ${null}         | ${null}     | ${false}    | ${false}   | ${null}          | ${`${MOCK_SEARCH_PATH}?search=${MOCK_SEARCH}&nav_source=navbar`}
    ${null}       | ${null}         | ${null}     | ${true}     | ${false}   | ${null}          | ${`${MOCK_SEARCH_PATH}?search=${MOCK_SEARCH}&nav_source=navbar&snippets=true`}
    ${null}       | ${null}         | ${null}     | ${false}    | ${true}    | ${null}          | ${`${MOCK_SEARCH_PATH}?search=${MOCK_SEARCH}&nav_source=navbar&search_code=true`}
    ${null}       | ${null}         | ${null}     | ${false}    | ${false}   | ${'test-branch'} | ${`${MOCK_SEARCH_PATH}?search=${MOCK_SEARCH}&nav_source=navbar&repository_ref=test-branch`}
    ${MOCK_GROUP} | ${null}         | ${null}     | ${false}    | ${false}   | ${null}          | ${`${MOCK_SEARCH_PATH}?search=${MOCK_SEARCH}&nav_source=navbar&group_id=${MOCK_GROUP.id}`}
    ${null}       | ${MOCK_PROJECT} | ${null}     | ${false}    | ${false}   | ${null}          | ${`${MOCK_SEARCH_PATH}?search=${MOCK_SEARCH}&nav_source=navbar&project_id=${MOCK_PROJECT.id}`}
    ${MOCK_GROUP} | ${MOCK_PROJECT} | ${null}     | ${false}    | ${false}   | ${null}          | ${`${MOCK_SEARCH_PATH}?search=${MOCK_SEARCH}&nav_source=navbar&project_id=${MOCK_PROJECT.id}&group_id=${MOCK_GROUP.id}`}
    ${MOCK_GROUP} | ${MOCK_PROJECT} | ${'issues'} | ${false}    | ${false}   | ${null}          | ${`${MOCK_SEARCH_PATH}?search=${MOCK_SEARCH}&nav_source=navbar&project_id=${MOCK_PROJECT.id}&group_id=${MOCK_GROUP.id}&scope=issues`}
    ${MOCK_GROUP} | ${MOCK_PROJECT} | ${'issues'} | ${true}     | ${false}   | ${null}          | ${`${MOCK_SEARCH_PATH}?search=${MOCK_SEARCH}&nav_source=navbar&project_id=${MOCK_PROJECT.id}&group_id=${MOCK_GROUP.id}&scope=issues&snippets=true`}
    ${MOCK_GROUP} | ${MOCK_PROJECT} | ${'issues'} | ${true}     | ${true}    | ${null}          | ${`${MOCK_SEARCH_PATH}?search=${MOCK_SEARCH}&nav_source=navbar&project_id=${MOCK_PROJECT.id}&group_id=${MOCK_GROUP.id}&scope=issues&snippets=true&search_code=true`}
    ${MOCK_GROUP} | ${MOCK_PROJECT} | ${'issues'} | ${true}     | ${true}    | ${'test-branch'} | ${`${MOCK_SEARCH_PATH}?search=${MOCK_SEARCH}&nav_source=navbar&project_id=${MOCK_PROJECT.id}&group_id=${MOCK_GROUP.id}&scope=issues&snippets=true&search_code=true&repository_ref=test-branch`}
  `('searchQuery', ({ group, project, scope, forSnippets, codeSearch, ref, expectedPath }) => {
    describe(`when group is ${group?.name}, project is ${project?.name}, scope is ${scope}, for_snippets is ${forSnippets}, code_search is ${codeSearch}, and ref is ${ref}`, () => {
      beforeEach(() => {
        createState({
          searchContext: {
            group,
            project,
            scope,
            for_snippets: forSnippets,
            code_search: codeSearch,
            ref,
          },
        });
        state.search = MOCK_SEARCH;
      });

      it(`should return ${expectedPath}`, () => {
        expect(getters.searchQuery(state)).toBe(expectedPath);
      });
    });
  });

  describe.each`
    group                     | group_metadata                   | project          | project_metadata                   | user        | expectedPath
    ${null}                   | ${null}                          | ${null}          | ${null}                            | ${'a_user'} | ${MOCK_ISSUE_PATH}
    ${null}                   | ${null}                          | ${null}          | ${null}                            | ${null}     | ${false}
    ${{ name: 'Test Group' }} | ${{ issues_path: 'group/path' }} | ${null}          | ${null}                            | ${null}     | ${'group/path'}
    ${{ name: 'Test Group' }} | ${{ issues_path: 'group/path' }} | ${{ id: '123' }} | ${{ issues_path: 'project/path' }} | ${null}     | ${'project/path'}
    ${{ name: 'Test Group' }} | ${{ issues_path: 'group/path' }} | ${{ id: '123' }} | ${{}}                              | ${null}     | ${false}
  `(
    'scopedIssuesPath',
    ({ group, group_metadata, project, project_metadata, user, expectedPath }) => {
      describe(`when group is ${group?.name} and project is ${project?.name}`, () => {
        beforeEach(() => {
          window.gon.current_username = user;

          createState({
            searchContext: {
              group,
              group_metadata,
              project,
              project_metadata,
            },
          });
        });

        it(`should return ${expectedPath}`, () => {
          expect(getters.scopedIssuesPath(state)).toBe(expectedPath);
        });
      });
    },
  );

  describe.each`
    group                     | group_metadata               | project                     | project_metadata               | user        | expectedPath
    ${null}                   | ${null}                      | ${null}                     | ${null}                        | ${'a_user'} | ${MOCK_MR_PATH}
    ${null}                   | ${null}                      | ${null}                     | ${null}                        | ${null}     | ${false}
    ${{ name: 'Test Group' }} | ${{ mr_path: 'group/path' }} | ${null}                     | ${null}                        | ${null}     | ${'group/path'}
    ${{ name: 'Test Group' }} | ${{ mr_path: 'group/path' }} | ${{ name: 'Test Project' }} | ${{ mr_path: 'project/path' }} | ${null}     | ${'project/path'}
  `('scopedMRPath', ({ group, group_metadata, project, project_metadata, user, expectedPath }) => {
    describe(`when group is ${group?.name} and project is ${project?.name}`, () => {
      beforeEach(() => {
        window.gon.current_username = user;

        createState({
          searchContext: {
            group,
            group_metadata,
            project,
            project_metadata,
          },
        });
      });

      it(`should return ${expectedPath}`, () => {
        expect(getters.scopedMRPath(state)).toBe(expectedPath);
      });
    });
  });

  describe.each`
    group         | project         | scope       | forSnippets | codeSearch | ref              | expectedPath
    ${null}       | ${null}         | ${null}     | ${false}    | ${false}   | ${null}          | ${`${MOCK_SEARCH_PATH}?search=${MOCK_SEARCH}&nav_source=navbar`}
    ${null}       | ${null}         | ${null}     | ${true}     | ${false}   | ${null}          | ${`${MOCK_SEARCH_PATH}?search=${MOCK_SEARCH}&nav_source=navbar&snippets=true`}
    ${null}       | ${null}         | ${null}     | ${false}    | ${true}    | ${null}          | ${`${MOCK_SEARCH_PATH}?search=${MOCK_SEARCH}&nav_source=navbar&search_code=true`}
    ${null}       | ${null}         | ${null}     | ${false}    | ${false}   | ${'test-branch'} | ${`${MOCK_SEARCH_PATH}?search=${MOCK_SEARCH}&nav_source=navbar&repository_ref=test-branch`}
    ${MOCK_GROUP} | ${null}         | ${null}     | ${false}    | ${false}   | ${null}          | ${`${MOCK_SEARCH_PATH}?search=${MOCK_SEARCH}&nav_source=navbar&group_id=${MOCK_GROUP.id}`}
    ${null}       | ${MOCK_PROJECT} | ${null}     | ${false}    | ${false}   | ${null}          | ${`${MOCK_SEARCH_PATH}?search=${MOCK_SEARCH}&nav_source=navbar&project_id=${MOCK_PROJECT.id}`}
    ${MOCK_GROUP} | ${MOCK_PROJECT} | ${null}     | ${false}    | ${false}   | ${null}          | ${`${MOCK_SEARCH_PATH}?search=${MOCK_SEARCH}&nav_source=navbar&project_id=${MOCK_PROJECT.id}&group_id=${MOCK_GROUP.id}`}
    ${MOCK_GROUP} | ${MOCK_PROJECT} | ${'issues'} | ${false}    | ${false}   | ${null}          | ${`${MOCK_SEARCH_PATH}?search=${MOCK_SEARCH}&nav_source=navbar&project_id=${MOCK_PROJECT.id}&group_id=${MOCK_GROUP.id}&scope=issues`}
    ${MOCK_GROUP} | ${MOCK_PROJECT} | ${'issues'} | ${true}     | ${false}   | ${null}          | ${`${MOCK_SEARCH_PATH}?search=${MOCK_SEARCH}&nav_source=navbar&project_id=${MOCK_PROJECT.id}&group_id=${MOCK_GROUP.id}&scope=issues&snippets=true`}
    ${MOCK_GROUP} | ${MOCK_PROJECT} | ${'issues'} | ${true}     | ${true}    | ${null}          | ${`${MOCK_SEARCH_PATH}?search=${MOCK_SEARCH}&nav_source=navbar&project_id=${MOCK_PROJECT.id}&group_id=${MOCK_GROUP.id}&scope=issues&snippets=true&search_code=true`}
    ${MOCK_GROUP} | ${MOCK_PROJECT} | ${'issues'} | ${true}     | ${true}    | ${'test-branch'} | ${`${MOCK_SEARCH_PATH}?search=${MOCK_SEARCH}&nav_source=navbar&project_id=${MOCK_PROJECT.id}&group_id=${MOCK_GROUP.id}&scope=issues&snippets=true&search_code=true&repository_ref=test-branch`}
  `('projectUrl', ({ group, project, scope, forSnippets, codeSearch, ref, expectedPath }) => {
    describe(`when group is ${group?.name}, project is ${project?.name}, scope is ${scope}, for_snippets is ${forSnippets}, code_search is ${codeSearch}, and ref is ${ref}`, () => {
      beforeEach(() => {
        createState({
          searchContext: {
            group,
            project,
            scope,
            for_snippets: forSnippets,
            code_search: codeSearch,
            ref,
          },
        });
        state.search = MOCK_SEARCH;
      });

      it(`should return ${expectedPath}`, () => {
        expect(getters.projectUrl(state)).toBe(expectedPath);
      });
    });
  });

  describe.each`
    group         | project         | scope       | forSnippets | codeSearch | ref              | expectedPath
    ${null}       | ${null}         | ${null}     | ${false}    | ${false}   | ${null}          | ${`${MOCK_SEARCH_PATH}?search=${MOCK_SEARCH}&nav_source=navbar`}
    ${null}       | ${null}         | ${null}     | ${true}     | ${false}   | ${null}          | ${`${MOCK_SEARCH_PATH}?search=${MOCK_SEARCH}&nav_source=navbar&snippets=true`}
    ${null}       | ${null}         | ${null}     | ${false}    | ${true}    | ${null}          | ${`${MOCK_SEARCH_PATH}?search=${MOCK_SEARCH}&nav_source=navbar&search_code=true`}
    ${null}       | ${null}         | ${null}     | ${false}    | ${false}   | ${'test-branch'} | ${`${MOCK_SEARCH_PATH}?search=${MOCK_SEARCH}&nav_source=navbar&repository_ref=test-branch`}
    ${MOCK_GROUP} | ${null}         | ${null}     | ${false}    | ${false}   | ${null}          | ${`${MOCK_SEARCH_PATH}?search=${MOCK_SEARCH}&nav_source=navbar&group_id=${MOCK_GROUP.id}`}
    ${null}       | ${MOCK_PROJECT} | ${null}     | ${false}    | ${false}   | ${null}          | ${`${MOCK_SEARCH_PATH}?search=${MOCK_SEARCH}&nav_source=navbar`}
    ${MOCK_GROUP} | ${MOCK_PROJECT} | ${null}     | ${false}    | ${false}   | ${null}          | ${`${MOCK_SEARCH_PATH}?search=${MOCK_SEARCH}&nav_source=navbar&group_id=${MOCK_GROUP.id}`}
    ${MOCK_GROUP} | ${MOCK_PROJECT} | ${'issues'} | ${false}    | ${false}   | ${null}          | ${`${MOCK_SEARCH_PATH}?search=${MOCK_SEARCH}&nav_source=navbar&group_id=${MOCK_GROUP.id}&scope=issues`}
    ${MOCK_GROUP} | ${MOCK_PROJECT} | ${'issues'} | ${true}     | ${false}   | ${null}          | ${`${MOCK_SEARCH_PATH}?search=${MOCK_SEARCH}&nav_source=navbar&group_id=${MOCK_GROUP.id}&scope=issues&snippets=true`}
    ${MOCK_GROUP} | ${MOCK_PROJECT} | ${'issues'} | ${true}     | ${true}    | ${null}          | ${`${MOCK_SEARCH_PATH}?search=${MOCK_SEARCH}&nav_source=navbar&group_id=${MOCK_GROUP.id}&scope=issues&snippets=true&search_code=true`}
    ${MOCK_GROUP} | ${MOCK_PROJECT} | ${'issues'} | ${true}     | ${true}    | ${'test-branch'} | ${`${MOCK_SEARCH_PATH}?search=${MOCK_SEARCH}&nav_source=navbar&group_id=${MOCK_GROUP.id}&scope=issues&snippets=true&search_code=true&repository_ref=test-branch`}
  `('groupUrl', ({ group, project, scope, forSnippets, codeSearch, ref, expectedPath }) => {
    describe(`when group is ${group?.name}, project is ${project?.name}, scope is ${scope}, for_snippets is ${forSnippets}, code_search is ${codeSearch}, and ref is ${ref}`, () => {
      beforeEach(() => {
        createState({
          searchContext: {
            group,
            project,
            scope,
            for_snippets: forSnippets,
            code_search: codeSearch,
            ref,
          },
        });
        state.search = MOCK_SEARCH;
      });

      it(`should return ${expectedPath}`, () => {
        expect(getters.groupUrl(state)).toBe(expectedPath);
      });
    });
  });

  describe.each`
    group         | project         | scope       | forSnippets | codeSearch | ref              | expectedPath
    ${null}       | ${null}         | ${null}     | ${false}    | ${false}   | ${null}          | ${`${MOCK_SEARCH_PATH}?search=${MOCK_SEARCH}&nav_source=navbar`}
    ${null}       | ${null}         | ${null}     | ${true}     | ${false}   | ${null}          | ${`${MOCK_SEARCH_PATH}?search=${MOCK_SEARCH}&nav_source=navbar&snippets=true`}
    ${null}       | ${null}         | ${null}     | ${false}    | ${true}    | ${null}          | ${`${MOCK_SEARCH_PATH}?search=${MOCK_SEARCH}&nav_source=navbar&search_code=true`}
    ${null}       | ${null}         | ${null}     | ${false}    | ${false}   | ${'test-branch'} | ${`${MOCK_SEARCH_PATH}?search=${MOCK_SEARCH}&nav_source=navbar&repository_ref=test-branch`}
    ${MOCK_GROUP} | ${null}         | ${null}     | ${false}    | ${false}   | ${null}          | ${`${MOCK_SEARCH_PATH}?search=${MOCK_SEARCH}&nav_source=navbar`}
    ${null}       | ${MOCK_PROJECT} | ${null}     | ${false}    | ${false}   | ${null}          | ${`${MOCK_SEARCH_PATH}?search=${MOCK_SEARCH}&nav_source=navbar`}
    ${MOCK_GROUP} | ${MOCK_PROJECT} | ${null}     | ${false}    | ${false}   | ${null}          | ${`${MOCK_SEARCH_PATH}?search=${MOCK_SEARCH}&nav_source=navbar`}
    ${MOCK_GROUP} | ${MOCK_PROJECT} | ${'issues'} | ${false}    | ${false}   | ${null}          | ${`${MOCK_SEARCH_PATH}?search=${MOCK_SEARCH}&nav_source=navbar&scope=issues`}
    ${MOCK_GROUP} | ${MOCK_PROJECT} | ${'issues'} | ${true}     | ${false}   | ${null}          | ${`${MOCK_SEARCH_PATH}?search=${MOCK_SEARCH}&nav_source=navbar&scope=issues&snippets=true`}
    ${MOCK_GROUP} | ${MOCK_PROJECT} | ${'issues'} | ${true}     | ${true}    | ${null}          | ${`${MOCK_SEARCH_PATH}?search=${MOCK_SEARCH}&nav_source=navbar&scope=issues&snippets=true&search_code=true`}
    ${MOCK_GROUP} | ${MOCK_PROJECT} | ${'issues'} | ${true}     | ${true}    | ${'test-branch'} | ${`${MOCK_SEARCH_PATH}?search=${MOCK_SEARCH}&nav_source=navbar&scope=issues&snippets=true&search_code=true&repository_ref=test-branch`}
  `('allUrl', ({ group, project, scope, forSnippets, codeSearch, ref, expectedPath }) => {
    describe(`when group is ${group?.name}, project is ${project?.name}, scope is ${scope}, for_snippets is ${forSnippets}, code_search is ${codeSearch}, and ref is ${ref}`, () => {
      beforeEach(() => {
        createState({
          searchContext: {
            group,
            project,
            scope,
            for_snippets: forSnippets,
            code_search: codeSearch,
            ref,
          },
        });
        state.search = MOCK_SEARCH;
      });

      it(`should return ${expectedPath}`, () => {
        expect(getters.allUrl(state)).toBe(expectedPath);
      });
    });
  });

  describe('defaultSearchOptions', () => {
    let mockGetters;

    beforeEach(() => {
      createState();
      mockGetters = {
        scopedIssuesPath: MOCK_ISSUE_PATH,
        scopedMRPath: MOCK_MR_PATH,
      };
    });

    describe('with a user', () => {
      beforeEach(() => {
        window.gon.current_username = MOCK_USERNAME;
      });

      it('returns the correct array', () => {
        expect(getters.defaultSearchOptions(state, mockGetters)).toStrictEqual(
          MOCK_DEFAULT_SEARCH_OPTIONS,
        );
      });

      it('returns the correct array if issues path is false', () => {
        mockGetters.scopedIssuesPath = undefined;
        expect(getters.defaultSearchOptions(state, mockGetters)).toStrictEqual(
          MOCK_DEFAULT_SEARCH_OPTIONS.slice(2, MOCK_DEFAULT_SEARCH_OPTIONS.length),
        );
      });

      describe('when feature flag mergeRequestDashboard is enabled', () => {
        beforeEach(() => {
          window.gon.features = { mergeRequestDashboard: true };
        });

        afterEach(() => {
          window.gon.features = {};
        });

        it('returns the correct array', () => {
          expect(getters.defaultSearchOptions(state, mockGetters)).toStrictEqual(
            MOCK_DASHBOARD_FLAG_ENABLED_SEARCH_OPTIONS,
          );
        });
      });
    });

    describe('without a user', () => {
      describe('with no project or group context', () => {
        beforeEach(() => {
          mockGetters = {
            scopedIssuesPath: false,
            scopedMRPath: false,
          };
        });

        it('returns an empty array', () => {
          expect(getters.defaultSearchOptions(state, mockGetters)).toEqual([]);
        });
      });

      describe('with a group context', () => {
        beforeEach(() => {
          createState({
            searchContext: MOCK_GROUP_SEARCH_CONTEXT,
          });

          mockGetters = {
            scopedIssuesPath: state.searchContext.group_metadata.issues_path,
            scopedMRPath: state.searchContext.group_metadata.mr_path,
          };
        });

        it('returns recent issues/merge requests options', () => {
          expect(getters.defaultSearchOptions(state, mockGetters)).toEqual([
            { href: '/mock-group/issues', text: 'Recent issues' },
            { href: '/mock-group/merge_requests', text: 'Recent merge requests' },
          ]);
        });
      });

      describe('with a project context', () => {
        beforeEach(() => {
          createState({
            searchContext: MOCK_PROJECT_SEARCH_CONTEXT,
          });

          mockGetters = {
            scopedIssuesPath: state.searchContext.project_metadata.issues_path,
            scopedMRPath: state.searchContext.project_metadata.mr_path,
          };
        });

        it('returns recent issues/merge requests options', () => {
          expect(getters.defaultSearchOptions(state, mockGetters)).toEqual([
            { href: '/mock-project/issues', text: 'Recent issues' },
            { href: '/mock-project/merge_requests', text: 'Recent merge requests' },
          ]);
        });
      });
    });
  });

  describe('scopedSearchOptions', () => {
    const mockGetters = {
      projectUrl: MOCK_PROJECT.path,
      groupUrl: MOCK_GROUP.path,
      allUrl: MOCK_ALL_PATH,
    };

    beforeEach(() => {
      createState({
        searchContext: {
          project: MOCK_PROJECT,
          group: MOCK_GROUP,
        },
      });
    });

    it('returns the correct array', () => {
      expect(getters.scopedSearchOptions(state, mockGetters)).toStrictEqual(
        MOCK_SCOPED_SEARCH_OPTIONS_DEF,
      );
    });
  });

  describe('scopedSearchGroup', () => {
    beforeEach(() => {
      createState();
    });

    it('returns the correct name', () => {
      state.search = 'pie';

      expect(getters.scopedSearchGroup(state, {}).name).toStrictEqual('Search for `pie` in...');

      state.commandChar = '@';
      expect(getters.scopedSearchGroup(state, {}).name).toStrictEqual(
        'Search for `pie` users in...',
      );
    });

    it('does not escape name', () => {
      state.search = '<pie`>#$%';

      expect(getters.scopedSearchGroup(state, {}).name).toStrictEqual(
        'Search for `<pie`>#$%` in...',
      );

      state.commandChar = '>';
      expect(getters.scopedSearchGroup(state, {}).name).toStrictEqual(
        'Search for `<pie`>#$%` pages in...',
      );
    });
  });

  describe('autocompleteGroupedSearchOptions', () => {
    const findGroupItems = (res, name) => res.find((group) => group.name === name).items;

    const totalResults = 4;
    const totalProjects = 2;

    const expectUniqueAutocompleteResults = (result) => {
      expect(result).toStrictEqual(mockGroupedAutocompleteOptions);

      expect(findGroupItems(result, 'Users').length).toBe(totalResults);
      expect(findGroupItems(result, 'Projects').length).toBe(totalProjects);
    };

    describe('without duplicates', () => {
      beforeEach(() => {
        createState();

        state.autocompleteOptions = mockAutocompleteOptions;
      });

      it('returns the correct grouped array', () => {
        expectUniqueAutocompleteResults(getters.autocompleteGroupedSearchOptions(state));
      });
    });

    describe('with duplicates', () => {
      beforeEach(() => {
        createState();

        state.autocompleteOptions = [
          ...mockAutocompleteOptions,
          {
            id: 5,
            category: 'Users',
            value: 'Sidney Jones5',
            label: 'mock_user_d',
            text: 'Sidney Jones5',
            href: '/mock_user_d',
            avatar_url:
              'https://www.gravatar.com/avatar/44ea2c04b290d985fff4bdc86f621721f1c9181071830582ebe8447e8156a1b1?s=80&d=identicon',
            avatar_size: 16,
            namespace: 'mock_user_d',
            entity_id: 5,
            entity_name: 'mock_user_d',
            extraAttrs: {
              'data-track-action': 'click_command_palette_item',
              'data-track-label': 'users',
            },
          },
          {
            category: 'Projects',
            id: 1,
            label: 'Gitlab Org / MockProject1 (duplicate)',
            value: 'MockProject1',
            url: 'project/1',
            avatar_url: '/project/avatar/1/avatar.png',
          },
        ];
      });

      it('returns the correct grouped array with duplicates removed', () => {
        expectUniqueAutocompleteResults(getters.autocompleteGroupedSearchOptions(state));
      });
    });
  });

  describe.each`
    search         | defaultSearchOptions           | scopedSearchOptions           | autocompleteGroupedSearchOptions     | expectedArray
    ${null}        | ${MOCK_DEFAULT_SEARCH_OPTIONS} | ${MOCK_SCOPED_SEARCH_GROUP}   | ${MOCK_GROUPED_AUTOCOMPLETE_OPTIONS} | ${MOCK_DEFAULT_SEARCH_OPTIONS}
    ${MOCK_SEARCH} | ${MOCK_DEFAULT_SEARCH_OPTIONS} | ${MOCK_SCOPED_SEARCH_OPTIONS} | ${[]}                                | ${MOCK_SCOPED_SEARCH_OPTIONS}
    ${MOCK_SEARCH} | ${MOCK_DEFAULT_SEARCH_OPTIONS} | ${[]}                         | ${MOCK_GROUPED_AUTOCOMPLETE_OPTIONS} | ${MOCK_SORTED_AUTOCOMPLETE_OPTIONS}
    ${MOCK_SEARCH} | ${MOCK_DEFAULT_SEARCH_OPTIONS} | ${MOCK_SCOPED_SEARCH_OPTIONS} | ${MOCK_GROUPED_AUTOCOMPLETE_OPTIONS} | ${MOCK_SCOPED_SEARCH_OPTIONS.concat(MOCK_SORTED_AUTOCOMPLETE_OPTIONS)}
    ${1}           | ${MOCK_DEFAULT_SEARCH_OPTIONS} | ${[]}                         | ${[]}                                | ${[]}
    ${'('}         | ${MOCK_DEFAULT_SEARCH_OPTIONS} | ${[]}                         | ${[]}                                | ${[]}
    ${'t'}         | ${MOCK_DEFAULT_SEARCH_OPTIONS} | ${MOCK_SCOPED_SEARCH_OPTIONS} | ${MOCK_GROUPED_AUTOCOMPLETE_OPTIONS} | ${MOCK_SORTED_AUTOCOMPLETE_OPTIONS}
    ${'te'}        | ${MOCK_DEFAULT_SEARCH_OPTIONS} | ${MOCK_SCOPED_SEARCH_OPTIONS} | ${MOCK_GROUPED_AUTOCOMPLETE_OPTIONS} | ${MOCK_SORTED_AUTOCOMPLETE_OPTIONS}
    ${'tes'}       | ${MOCK_DEFAULT_SEARCH_OPTIONS} | ${MOCK_SCOPED_SEARCH_OPTIONS} | ${MOCK_GROUPED_AUTOCOMPLETE_OPTIONS} | ${MOCK_SCOPED_SEARCH_OPTIONS.concat(MOCK_SORTED_AUTOCOMPLETE_OPTIONS)}
  `(
    'searchOptions',
    ({
      search,
      defaultSearchOptions,
      scopedSearchOptions,
      autocompleteGroupedSearchOptions,
      expectedArray,
    }) => {
      describe(`when search is ${search} and the defaultSearchOptions${
        defaultSearchOptions.length ? '' : ' do not'
      } exist, scopedSearchOptions${
        scopedSearchOptions.length ? '' : ' do not'
      } exist, and autocompleteGroupedSearchOptions${
        autocompleteGroupedSearchOptions.length ? '' : ' do not'
      } exist`, () => {
        const mockGetters = {
          defaultSearchOptions,
          scopedSearchOptions,
          autocompleteGroupedSearchOptions,
        };

        beforeEach(() => {
          createState();
          state.search = search;
        });

        it(`should return the correct combined array`, () => {
          expect(getters.searchOptions(state, mockGetters)).toStrictEqual(expectedArray);
        });
      });
    },
  );

  describe.each(['>', ''])('isCommandMode', (commandChar) => {
    beforeEach(() => {
      createState();
      state.commandChar = commandChar;
    });

    it(`returns ${commandChar !== ''} if commandchar: "${commandChar}"`, () => {
      expect(getters.isCommandMode(state)).toBe(commandChar !== '');
    });
  });

  describe.each`
    commandChar | header
    ${'>'}      | ${'Search for `%{searchTerm}` pages in...'}
    ${'@'}      | ${'Search for `%{searchTerm}` users in...'}
    ${':'}      | ${'Search for `%{searchTerm}` projects in...'}
    ${'~'}      | ${'Search for `%{searchTerm}` files in...'}
    ${'}'}      | ${'Search for `%{searchTerm}` in...'}
  `('scopedSearchGroup', ({ commandChar, header }) => {
    beforeEach(() => {
      createState();
      state.commandChar = commandChar;
      state.search = 'test';
    });

    it(`returns group header based on commandchar`, () => {
      expect(getters.scopedSearchGroup(state, getters)).toStrictEqual({
        items: expect.any(Function),
        name: sprintf(header, { searchTerm: state.search }),
      });
    });
  });
});
