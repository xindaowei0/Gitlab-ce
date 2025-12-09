import { shallowMountExtended } from 'helpers/vue_test_utils_helper';
import PersonalAccessTokenMetadata from '~/personal_access_tokens/components/personal_access_token_metadata.vue';

describe('PersonalAccessTokenMetadata', () => {
  let wrapper;

  const mockToken = {
    granular: true,
    createdAt: '2025-01-01T00:00:00Z',
  };

  const createComponent = ({ token = mockToken } = {}) => {
    wrapper = shallowMountExtended(PersonalAccessTokenMetadata, {
      propsData: { token },
    });
  };

  beforeEach(() => {
    createComponent();
  });

  describe('token type', () => {
    it('shows fine-grained token label when granular', () => {
      expect(wrapper.text()).toMatch(/Type\s+Fine-grained token/);
    });

    it('shows legacy token label when not granular', () => {
      createComponent({
        token: { ...mockToken, granular: false },
      });

      expect(wrapper.text()).toMatch(/Type\s+Legacy token/);
    });
  });

  describe('dates', () => {
    it('renders created timestamp', () => {
      expect(wrapper.text()).toMatch(/Created\s+January 1, 2025 at 12:00:00 AM GMT/);
    });
  });
});
