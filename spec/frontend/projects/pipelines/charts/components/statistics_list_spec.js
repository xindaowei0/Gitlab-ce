/**
 * NOTE: the link to failed pipelines cannot be included in GlSingleStat as it is currently implemented.
 * Relevant lines in this file have been removed.
 *
 * See https://gitlab.com/gitlab-org/gitlab/-/merge_requests/141307#note_1766620265 for more details.
 */
import { shallowMount } from '@vue/test-utils';
import Component from '~/projects/pipelines/charts/components/statistics_list.vue';
import { counts } from '../mock_data';

describe('StatisticsList', () => {
  let wrapper;

  beforeEach(() => {
    wrapper = shallowMount(Component, {
      propsData: {
        counts,
      },
    });
  });

  it('displays the counts data with labels', () => {
    expect(wrapper.element).toMatchSnapshot();
  });
});
