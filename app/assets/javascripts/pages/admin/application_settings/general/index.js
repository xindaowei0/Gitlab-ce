import { initSilentModeSettings } from '~/silent_mode_settings';
import { initApplicationSettingsGeneral } from '~/application_settings/general';
import initAccountAndLimitsSection from '../account_and_limits';
import initGitpod from '../gitpod';
import initSignupRestrictions from '../signup_restrictions';

(() => {
  initAccountAndLimitsSection();
  initGitpod();
  initSignupRestrictions();
  initSilentModeSettings();
  initApplicationSettingsGeneral({ showOrganizationSelect: true });
})();
