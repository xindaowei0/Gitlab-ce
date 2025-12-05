import Vue from 'vue';
import { parseBoolean } from '~/lib/utils/common_utils';
import RecoveryCodes from './components/recovery_codes.vue';
import TwoFactorActionConfirm from './components/two_factor_action_confirm.vue';
import EmailOtpActionConfirm from './components/email_otp_action_confirm.vue';

export const initRecoveryCodes = () => {
  const el = document.querySelector('.js-2fa-recovery-codes');

  if (!el) {
    return false;
  }

  const { codes, redirectPath, showSuccessAlert } = el.dataset;

  return new Vue({
    el,
    render(createElement) {
      return createElement(RecoveryCodes, {
        props: {
          codes: JSON.parse(codes),
          redirectPath,
          showSuccessAlert,
        },
      });
    },
  });
};

export const initTwoFactorConfirm = () => {
  document.querySelectorAll('.js-two-factor-action-confirm').forEach((el) => {
    const { modalTitle, buttonText, icon, message, method, passwordRequired, path, size, variant } =
      el.dataset;

    // eslint-disable-next-line no-new
    new Vue({
      el,
      render(createElement) {
        return createElement(TwoFactorActionConfirm, {
          props: {
            modalTitle,
            buttonText,
            icon,
            message,
            method,
            passwordRequired: parseBoolean(passwordRequired),
            path,
            size,
            variant,
          },
        });
      },
    });
  });
};

export const initEmailOtpConfirm = () => {
  const el = document.getElementById('js-email-otp-action-confirm');

  if (!el) {
    return false;
  }

  const { helpText, disabled, emailOtpRequired, path } = el.dataset;

  return new Vue({
    el,
    render(createElement) {
      return createElement(EmailOtpActionConfirm, {
        props: {
          helpText,
          disabled: parseBoolean(disabled),
          emailOtpRequired: parseBoolean(emailOtpRequired),
          path,
        },
      });
    },
  });
};
