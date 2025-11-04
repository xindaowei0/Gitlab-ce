import { GlModal } from '@gitlab/ui';
import { shallowMountExtended } from 'helpers/vue_test_utils_helper';
import RefTrackingSelection from '~/security_configuration/components/ref_tracking_selection.vue';

describe('RefTrackingSelection component', () => {
  let wrapper;

  const createComponent = ({ isVisible = true } = {}) => {
    wrapper = shallowMountExtended(RefTrackingSelection, {
      propsData: { isVisible },
    });
  };

  const findModal = () => wrapper.findComponent(GlModal);

  describe('modal visibility', () => {
    it.each([false, true])(
      'renders a "GlModal" with correct visibility when isVisible is set to "%s"',
      (isVisible) => {
        createComponent({ isVisible });

        expect(findModal().props('visible')).toBe(isVisible);
      },
    );
  });

  describe('modal rendering', () => {
    beforeEach(() => {
      createComponent();
    });

    it('displays the correct title', () => {
      expect(findModal().props('title')).toBe('Track new ref');
    });

    it('displays placeholder text', () => {
      expect(wrapper.text()).toContain('Track a new ref placeholder');
    });

    it('configures primary action button', () => {
      expect(findModal().props('actionPrimary')).toEqual({
        text: 'Track ref',
        attributes: {
          variant: 'confirm',
        },
      });
    });

    it('configures cancel action button', () => {
      expect(findModal().props('actionCancel')).toEqual({
        text: 'Cancel',
      });
    });

    it('sets modal id correctly', () => {
      expect(findModal().props('modalId')).toBe('track-ref-selection-modal');
    });

    it('sets modal size to small', () => {
      expect(findModal().props('size')).toBe('sm');
    });
  });

  describe('user interactions', () => {
    beforeEach(() => {
      createComponent();
    });

    it('emits "cancel" event when modal is hidden', () => {
      findModal().vm.$emit('hidden');

      expect(wrapper.emitted('cancel')).toHaveLength(1);
    });
  });
});
