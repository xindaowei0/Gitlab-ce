import { GlAlert, GlButton, GlModal } from '@gitlab/ui';
import { mount } from '@vue/test-utils';
import { nextTick } from 'vue';
import { useMockLocationHelper } from 'helpers/mock_window_location_helper';
import WebIdeOAuthApplicationCallout, {
  I18N_WEB_IDE_OAUTH_APPLICATION_CALLOUT,
} from '~/ide/components/oauth_application_callout.vue';

describe('WebIdeOAuthApplicationCallout', () => {
  const mockResetApplicationSettings = jest.fn();
  useMockLocationHelper();

  let wrapper;

  const findAlert = () => wrapper.findComponent(GlAlert);
  const findButton = () => wrapper.findComponent(GlButton);
  const findModal = () => wrapper.findComponent(GlModal);

  const createWrapper = () => {
    wrapper = mount(WebIdeOAuthApplicationCallout, {
      provide: {
        resetApplicationSettings: mockResetApplicationSettings,
      },
    });
  };

  beforeEach(() => {
    createWrapper();
  });

  it('renders alert', () => {
    expect(findAlert().exists()).toBe(true);
    expect(findButton().text()).toBe(I18N_WEB_IDE_OAUTH_APPLICATION_CALLOUT.alertButtonText);
  });

  describe('on restore button click', () => {
    beforeEach(async () => {
      findButton().vm.$emit('click');
      await nextTick();
    });

    it('shows modal if restore button is clicked', () => {
      const modal = findModal();
      expect(modal.props('modalId')).toBe('restore-to-default-modal');
      expect(modal.props('visible')).toBe(true);
    });

    it('calls reset application settings on modal primary action click', async () => {
      findModal().vm.$emit('primary');
      await nextTick();

      expect(mockResetApplicationSettings).toHaveBeenCalledTimes(1);
      expect(window.location.reload).toHaveBeenCalledTimes(1);
    });
  });
});
