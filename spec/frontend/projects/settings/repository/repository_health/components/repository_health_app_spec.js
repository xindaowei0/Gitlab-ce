import { shallowMount } from '@vue/test-utils';
import { getRepositoryHealth } from '~/api/projects_api';
import RepositoryHealthApp from '~/projects/settings/repository/repository_health/components/repository_health_app.vue';

jest.mock('~/lib/utils/axios_utils');
jest.mock('~/api/projects_api', () => ({
  getRepositoryHealth: jest.fn().mockResolvedValue({
    data: {
      size: 42002816,
    },
  }),
}));

describe('RepositoryHealthApp', () => {
  let wrapper;

  const defaultProps = {
    projectId: 9342,
  };

  const createComponent = () => {
    wrapper = shallowMount(RepositoryHealthApp, {
      propsData: {
        ...defaultProps,
      },
    });
  };

  beforeEach(() => {
    createComponent();
  });

  it('renders title', () => {
    expect(wrapper.text()).toContain('Repository health');
  });

  it('calls getRepositoryHealth', () => {
    expect(getRepositoryHealth).toHaveBeenCalledWith(defaultProps.projectId);
  });
});
