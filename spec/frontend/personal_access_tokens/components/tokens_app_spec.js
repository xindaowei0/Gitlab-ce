import { shallowMountExtended } from 'helpers/vue_test_utils_helper';
import TokensApp from '~/personal_access_tokens/components/tokens_app.vue';
import AccessTokens from '~/vue_shared/access_tokens/components/access_tokens.vue';
import AccessTokenTable from '~/vue_shared/access_tokens/components/access_token_table.vue';
import TokensCrud from '~/personal_access_tokens/components/tokens_crud.vue';
import { stubComponent } from 'helpers/stub_component';

describe('Personal access tokens app component', () => {
  let wrapper;
  const tokenScopes = ['A', 'B', 'C'];
  const tokens = [{ id: 1 }, { id: 2 }];

  const createWrapper = ({ fineGrainedPersonalAccessTokens = true } = {}) => {
    wrapper = shallowMountExtended(TokensApp, {
      propsData: {
        id: 5,
        tokenName: 'token name',
        tokenDescription: 'token description',
        tokenScopes,
      },
      provide: {
        glFeatures: { fineGrainedPersonalAccessTokens },
      },
      stubs: {
        AccessTokens: stubComponent(AccessTokens, {
          render() {
            return this.$scopedSlots.table({ tokens, busy: true });
          },
        }),
      },
    });
  };

  const findAccessTokens = () => wrapper.findComponent(AccessTokens);
  const findTokensCrud = () => wrapper.findComponent(TokensCrud);
  const findAccessTokenTable = () => wrapper.findComponent(AccessTokenTable);

  describe('on page load', () => {
    beforeEach(() => createWrapper());

    it('shows access tokens component', () => {
      createWrapper();

      expect(findAccessTokens().props()).toEqual({
        id: 5,
        tokenName: 'token name',
        tokenDescription: 'token description',
        tokenScopes,
        showAvatar: false,
      });
    });

    it('shows tokens crud', () => {
      expect(findTokensCrud().props()).toEqual({ tokens, loading: true });
    });

    it('does not show access token table', () => {
      expect(findAccessTokenTable().exists()).toBe(false);
    });
  });

  describe('when fineGrainedPersonalAccessTokens feature flag is disabled', () => {
    beforeEach(() => createWrapper({ fineGrainedPersonalAccessTokens: false }));

    it('does not show tokens crud', () => {
      expect(findTokensCrud().exists()).toBe(false);
    });

    it('shows access token table', () => {
      expect(findAccessTokenTable().props()).toEqual({ tokens, busy: true });
    });
  });
});
