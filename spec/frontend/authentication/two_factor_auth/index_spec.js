import { createWrapper } from '@vue/test-utils';
import { setHTMLFixture, resetHTMLFixture } from 'helpers/fixtures';
import { initRecoveryCodes } from '~/authentication/two_factor_auth';
import RecoveryCodes from '~/authentication/two_factor_auth/components/recovery_codes.vue';
import { codesJsonString, codes, redirectPath } from './mock_data';

describe('initRecoveryCodes', () => {
  let wrapper;

  const findRecoveryCodesComponent = () => wrapper.findComponent(RecoveryCodes);

  beforeEach(() => {
    setHTMLFixture(
      `<div class='js-2fa-recovery-codes' data-codes='${codesJsonString}' data-redirect-path='${redirectPath}'></div>`,
    );
    wrapper = createWrapper(initRecoveryCodes());
  });

  afterEach(() => {
    resetHTMLFixture();
  });

  it('parses `data-codes` and passes to `RecoveryCodes` as `codes` prop', () => {
    expect(findRecoveryCodesComponent().props('codes')).toEqual(codes);
  });

  it('parses `data-profile-account-path` and passes to `RecoveryCodes` as `redirectPath` prop', () => {
    expect(findRecoveryCodesComponent().props('redirectPath')).toEqual(redirectPath);
  });
});
