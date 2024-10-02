import { shallowMount, RouterLinkStub } from '@vue/test-utils';
import { GlButton } from '@gitlab/ui';
import HeaderArea from '~/repository/components/header_area.vue';
import Breadcrumbs from '~/repository/components/header_area/breadcrumbs.vue';
import BlobControls from '~/repository/components/header_area/blob_controls.vue';

const defaultMockRoute = {
  name: 'blobPath',
};

describe('HeaderArea', () => {
  let wrapper;

  const createComponent = (props = {}) => {
    return shallowMount(HeaderArea, {
      propsData: {
        projectPath: 'test/project',
        historyLink: '/history',
        refType: 'branch',
        ...props,
      },
      stubs: {
        RouterLink: RouterLinkStub,
      },
      mocks: {
        $route: {
          defaultMockRoute,
          params: {
            path: '',
          },
          meta: {
            refType: '',
          },
          query: {
            ref_type: '',
          },
        },
      },
    });
  };

  it('renders the component', () => {
    wrapper = createComponent();
    expect(wrapper.exists()).toBe(true);
  });

  it('renders Breadcrumbs component', () => {
    wrapper = createComponent();
    expect(wrapper.findComponent(Breadcrumbs).exists()).toBe(true);
  });

  it('renders BlobControls component with correct props', () => {
    wrapper = createComponent({ refType: 'branch' });
    const blobControls = wrapper.findComponent(BlobControls);
    expect(blobControls.exists()).toBe(true);
    expect(blobControls.props('projectPath')).toBe('test/project');
    expect(blobControls.props('refType')).toBe('branch');
  });

  it('renders History button with correct href', () => {
    wrapper = createComponent();
    const historyButton = wrapper.findComponent(GlButton);
    expect(historyButton.exists()).toBe(true);
    expect(historyButton.attributes('href')).toContain('/history');
  });
});
