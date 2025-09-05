import { GlBanner } from '@gitlab/ui';
import { shallowMount } from '@vue/test-utils';
import { makeMockUserCalloutDismisser } from 'helpers/mock_user_callout_dismisser';
import ErrorTrackingDeprecationBanner from '~/error_tracking/components/error_tracking_deprecation_banner.vue';

describe('ErrorTrackingDeprecationBanner', () => {
  let wrapper;
  let dismissSpy;

  const createComponent = ({ shouldShowCallout = true } = {}) => {
    dismissSpy = jest.fn();

    wrapper = shallowMount(ErrorTrackingDeprecationBanner, {
      stubs: {
        UserCalloutDismisser: makeMockUserCalloutDismisser({
          dismiss: dismissSpy,
          shouldShowCallout,
        }),
      },
    });
  };

  const findBanner = () => wrapper.findComponent(GlBanner);

  describe('when mounted', () => {
    describe('banner rendering', () => {
      beforeEach(() => {
        createComponent();
      });

      it('renders the banner', () => {
        expect(findBanner().exists()).toBe(true);
      });

      it('sets the correct props on GlBanner', () => {
        expect(findBanner().props()).toMatchObject({
          variant: 'warning',
          buttonText: 'Learn More',
          buttonLink: '/help/operations/error_tracking.md',
        });
      });

      it('displays the correct title', () => {
        expect(findBanner().attributes('title')).toBe('Error Tracking is being deprecated');
      });
    });

    describe('when banner is dismissed', () => {
      it('calls the dismiss function', () => {
        createComponent();
        findBanner().vm.$emit('close');
        expect(dismissSpy).toHaveBeenCalled();
      });
    });

    describe('when shouldShowCallout is false', () => {
      it('does not render the banner', () => {
        createComponent({ shouldShowCallout: false });
        expect(findBanner().exists()).toBe(false);
      });
    });
  });
});
