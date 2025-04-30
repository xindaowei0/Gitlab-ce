import {
  initAccessTokenTableApp,
  initExpiresAtField,
  initNewAccessTokenApp,
  initNewestAccessTokenApp,
  initTokensApp,
} from '~/access_tokens';

initAccessTokenTableApp();
initExpiresAtField();
initTokensApp();

if (gon.features?.migrateUserAccessTokensUi) {
  initNewestAccessTokenApp();
} else {
  initNewAccessTokenApp();
}
