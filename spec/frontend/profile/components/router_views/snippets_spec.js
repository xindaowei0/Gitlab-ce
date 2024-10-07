import UserProfileSnippets from '~/profile/components/router_views/snippets.vue';
import SnippetsList from '~/profile/components/snippets/snippets_list.vue';
import { shallowMountExtended } from 'helpers/vue_test_utils_helper';

describe('UserProfileSnippets', () => {
  let wrapper;

  const createComponent = () => {
    wrapper = shallowMountExtended(UserProfileSnippets);
  };

  it('renders snippets list', () => {
    createComponent();

    expect(wrapper.findComponent(SnippetsList).exists()).toBe(true);
  });
});
