import { shallowMountExtended } from 'helpers/vue_test_utils_helper';
import TrialStatus from '~/super_sidebar/components/trial_status.vue';
import TrialStatusWidget from 'ee_component/contextual_sidebar/components/trial_status_widget.vue';
import TrialStatusPopover from 'ee_component/contextual_sidebar/components/trial_status_popover.vue';

describe('Trial Status widget', () => {
  let wrapper;

  const createWrapper = () => {
    wrapper = shallowMountExtended(TrialStatus);
  };

  const findTrialStatusWidget = () => wrapper.findComponent(TrialStatusWidget);
  const findTrialStatusPopover = () => wrapper.findComponent(TrialStatusPopover);

  it('renders the widget correctly', () => {
    createWrapper();

    expect(findTrialStatusWidget().exists()).toBe(true);
    expect(findTrialStatusPopover().exists()).toBe(true);
  });
});
