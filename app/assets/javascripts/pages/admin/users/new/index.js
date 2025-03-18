import {
  setupInternalUserRegexHandler,
  initAdminNewUserOrganizationField,
} from '~/admin/users/new';
import { initAccessLevelRadios } from '~/admin/users/access_level_radios';

setupInternalUserRegexHandler();
initAdminNewUserOrganizationField();
initAccessLevelRadios();
