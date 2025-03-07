import { RouterLinkStub } from '@vue/test-utils';
import { GlDisclosureDropdownItem } from '@gitlab/ui';
import { shallowMountExtended } from 'helpers/vue_test_utils_helper';
import setWindowLocation from 'helpers/set_window_location_helper';
import RepositoryOverflowMenu from '~/repository/components/header_area/repository_overflow_menu.vue';
import PermalinkDropdownItem from '~/repository/components/header_area/permalink_dropdown_item.vue';

const testPath = '/-/tree/ref_type=heads';

const defaultMockRoute = {
  params: {
    path: '/-/tree',
  },
  meta: {
    refType: '',
  },
  query: {
    ref_type: '',
  },
  name: 'treePathDecoded',
  fullPath: testPath,
};

describe('RepositoryOverflowMenu', () => {
  let wrapper;

  const findDropdownItems = () => wrapper.findAllComponents(GlDisclosureDropdownItem);
  const findDropdownItemWithText = (text) =>
    findDropdownItems().wrappers.find((x) => x.props('item').text === text);
  const findCompareItem = () => findDropdownItemWithText('Compare');
  const findPermalinkItem = () => wrapper.findComponent(PermalinkDropdownItem);

  const createComponent = (route = {}, provide = {}) => {
    return shallowMountExtended(RepositoryOverflowMenu, {
      provide: {
        comparePath: null,
        ...provide,
      },
      stubs: {
        RouterLink: RouterLinkStub,
      },
      mocks: {
        $route: {
          ...defaultMockRoute,
          ...route,
        },
      },
    });
  };

  beforeEach(() => {
    setWindowLocation(testPath);
    wrapper = createComponent();
  });

  it('renders the component', () => {
    expect(wrapper.exists()).toBe(true);
  });

  describe('Compare item', () => {
    it('does not render Compare button for root ref', () => {
      wrapper = createComponent({ params: { path: '/-/tree/new-branch-3' } });
      expect(findCompareItem()).toBeUndefined();
    });

    it('renders Compare button for non-root ref', () => {
      wrapper = createComponent(
        { params: { path: '/-/tree/new-branch-3' } },
        { comparePath: 'test/project/-/compare?from=master&to=new-branch-3' },
      );
      expect(findCompareItem().exists()).toBe(true);
      expect(findCompareItem().props('item')).toMatchObject({
        href: 'test/project/-/compare?from=master&to=new-branch-3',
      });
    });

    it('does not render compare button when comparePath is not provided', () => {
      wrapper = createComponent();
      expect(findCompareItem()).toBeUndefined();
    });
  });

  describe('Permalink item', () => {
    it('renders Permalink button for non-root route', () => {
      expect(findPermalinkItem().props('permalinkPath')).toBe(testPath);
    });

    it('renders Permalink button with window href for root route', () => {
      wrapper = createComponent({ fullPath: '/' });
      expect(findPermalinkItem().props('permalinkPath')).toBe(
        'http://test.host/-/tree/ref_type=heads',
      );
    });
  });
});
