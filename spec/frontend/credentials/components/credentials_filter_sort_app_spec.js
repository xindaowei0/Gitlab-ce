import { GlFilteredSearch, GlSorting } from '@gitlab/ui';
import { shallowMount } from '@vue/test-utils';
import CredentialsFilterSortApp from '~/credentials/components/credentials_filter_sort_app.vue';
import { goTo } from '~/credentials/utils';

jest.mock('~/credentials/utils', () => ({
  ...jest.requireActual('~/credentials/utils'),
  initializeValuesFromQuery: () => ({
    sorting: { value: 'expires', isAsc: true },
    tokens: [],
  }),
  goTo: jest.fn(),
}));

describe('CredentialsFilterSortApp', () => {
  let wrapper;

  const createComponent = () => {
    wrapper = shallowMount(CredentialsFilterSortApp);
  };

  const findFilteredSearch = () => wrapper.findComponent(GlFilteredSearch);
  const findSorting = () => wrapper.findComponent(GlSorting);

  it('reloads the page with correct parameters when the search is submitted', () => {
    createComponent();
    findFilteredSearch().vm.$emit('submit', [
      { type: 'search', value: { data: '', operator: '=' } },
    ]);

    expect(goTo).toHaveBeenCalledWith('expires', true, [
      { type: 'search', value: { data: '', operator: '=' } },
    ]);
  });

  it('reloads the page with correct parameters when sorting is changed', () => {
    createComponent();
    findSorting().vm.$emit('sortByChange', 'name');

    expect(goTo).toHaveBeenCalledWith('name', true, []);
  });

  it('reloads the page with correct parameters when sorting direction is changed', () => {
    createComponent();
    findSorting().vm.$emit('sortDirectionChange', false);

    expect(goTo).toHaveBeenCalledWith('expires', false, []);
  });

  it('removes all tokens if ssh or gpg keys are chosen', async () => {
    createComponent();
    const filteredSearch = findFilteredSearch();
    await filteredSearch.vm.$emit('input', [
      { type: 'search', value: { data: '', operator: '=' } },
      { type: 'filter', value: { data: 'personal_access_tokens', operator: '=' } },
    ]);
    expect(wrapper.vm.tokens).toHaveLength(2);

    await filteredSearch.vm.$emit('input', [
      { type: 'search', value: { data: '', operator: '=' } },
      { type: 'filter', value: { data: 'ssh_keys', operator: '=' } },
    ]);

    expect(wrapper.vm.tokens).toHaveLength(1);
  });

  it('removes all available tokens if ssh or gpg keys are chosen', async () => {
    createComponent();
    const filteredSearch = findFilteredSearch();
    expect(filteredSearch.props('availableTokens')).toHaveLength(6);

    await filteredSearch.vm.$emit('input', [
      { type: 'filter', value: { data: 'ssh_keys', operator: '=' } },
    ]);

    expect(filteredSearch.props('availableTokens')).toHaveLength(1);
  });
});
