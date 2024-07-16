import { GlButton, GlModal } from '@gitlab/ui';
import { shallowMount } from '@vue/test-utils';
import InfoApp from '~/performance_bar/components/info_modal/info_app.vue';
import { defaultCurrentRequest } from './constants';

let wrapper;

const createComponent = ({ props = {} } = {}) => {
  wrapper = shallowMount(InfoApp, {
    propsData: {
      currentRequest: defaultCurrentRequest,
      ...props,
    },
  });
};

const findGlModal = () => wrapper.findComponent(GlModal);
const findInfoButton = () => wrapper.findComponent(GlButton);

describe('InfoApp component', () => {
  describe('information button', () => {
    beforeEach(() => {
      createComponent();
    });

    it('renders button and passes correct props', () => {
      expect(findInfoButton().exists()).toBe(true);
      expect(findInfoButton().props()).toMatchObject({
        disabled: false,
        icon: 'information-o',
        variant: 'link',
      });
    });

    it('does not show the modal', () => {
      expect(findGlModal().props().visible).toBe(false);
    });

    describe('when clicked', () => {
      beforeEach(() => {
        findInfoButton().vm.$emit('click');
      });

      it('opens the modal', () => {
        expect(findGlModal().props().visible).toBe(true);
      });
    });
  });
});
