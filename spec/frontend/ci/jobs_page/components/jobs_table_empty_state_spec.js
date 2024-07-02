import { GlEmptyState } from '@gitlab/ui';
import { shallowMount } from '@vue/test-utils';
import JobsTableEmptyState from '~/ci/jobs_page/components/jobs_table_empty_state.vue';

describe('Jobs table empty state', () => {
  let wrapper;

  const emptyStateSvgPath = 'illustrations/empty-state/empty-pipeline-md.svg';

  const findEmptyState = () => wrapper.findComponent(GlEmptyState);

  const createComponent = () => {
    wrapper = shallowMount(JobsTableEmptyState, {
      provide: {
        emptyStateSvgPath,
      },
    });
  };

  beforeEach(() => {
    createComponent();
  });

  it('displays empty state', () => {
    expect(findEmptyState().exists()).toBe(true);
  });

  it('shows an empty state image', () => {
    expect(findEmptyState().props('svgPath')).toBe(emptyStateSvgPath);
  });
});
