import { shallowMount } from '@vue/test-utils';
import { defineComponent, nextTick } from 'vue';
import Tracking from '~/tracking';
import TrackEvent from '~/vue_shared/directives/track_event';

jest.mock('~/tracking');

describe('TrackEvent directive', () => {
  let wrapper;

  const clickButton = () => wrapper.find('button').trigger('click');

  const DummyTrackComponent = defineComponent({
    directives: {
      TrackEvent,
    },
    props: {
      category: {
        type: String,
        required: false,
        default: '',
      },
      action: {
        type: String,
        required: false,
        default: '',
      },
      label: {
        type: String,
        required: false,
        default: '',
      },
    },
    template: '<button v-track-event="{ category, action, label }"></button>',
  });

  const mountComponent = ({ props = {} } = {}) => {
    wrapper = shallowMount(DummyTrackComponent, {
      props, // Using props consistently for Vue 3
    });
  };

  beforeEach(() => {
    jest.clearAllMocks();
  });

  it('does not track the event if required arguments are not provided', async () => {
    mountComponent();
    await nextTick();
    await clickButton();

    expect(Tracking.event).not.toHaveBeenCalled();
  });

  it('tracks event on click if tracking info provided', async () => {
    mountComponent({
      props: {
        category: 'Tracking',
        action: 'click_trackable_btn',
        label: 'Trackable Info',
      },
    });

    await nextTick();
    await clickButton();

    expect(Tracking.event).toHaveBeenCalledWith('Tracking', 'click_trackable_btn', {
      label: 'Trackable Info',
    });
  });
});
