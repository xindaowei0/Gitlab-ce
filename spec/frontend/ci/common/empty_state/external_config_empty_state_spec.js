import { GlEmptyState } from '@gitlab/ui';
import { shallowMount } from '@vue/test-utils';
import ExternalConfigEmptyState from '~/ci/common/empty_state/external_config_empty_state.vue';

const emptyStateIllustrationPath = 'illustrations/empty-state/empty-pipeline-md.svg';

describe('ExternalConfigEmptyState', () => {
  let wrapper;

  const createComponent = (provide = {}) => {
    wrapper = shallowMount(ExternalConfigEmptyState, {
      provide: {
        emptyStateIllustrationPath,
        ...provide,
      },
    });
  };

  const findEmptyState = () => wrapper.findComponent(GlEmptyState);

  beforeEach(() => {
    createComponent();
  });

  it('renders the empty state with correct props', () => {
    expect(findEmptyState().props()).toMatchObject({
      title: "This project's pipeline configuration is located outside this repository",
      description:
        'To edit the pipeline configuration, you must go to the project or external site that hosts the file.',
      svgPath: emptyStateIllustrationPath,
    });
  });
});
