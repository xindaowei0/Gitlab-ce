import {
  setupInternalUserRegexHandler,
  initAdminNewUserOrganizationField,
} from '~/admin/users/new';
import { initAccessLevel } from '~/admin/users/access_level';

setupInternalUserRegexHandler();
initAdminNewUserOrganizationField();
initAccessLevel();
