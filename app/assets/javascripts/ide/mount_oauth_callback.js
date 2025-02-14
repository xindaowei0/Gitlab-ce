import { oauthCallback } from '@gitlab/web-ide';
import { IDE_ELEMENT_ID } from '~/ide/constants';
import { createAlert } from '~/alert';
import { __, s__ } from '~/locale';

import { getBaseConfig, getOAuthConfig } from './lib/gitlab_web_ide';

export const mountOAuthCallback = async () => {
  const el = document.getElementById(IDE_ELEMENT_ID);

  try {
    await oauthCallback({
      ...getBaseConfig(),
      username: gon.current_username,
      auth: getOAuthConfig(el.dataset),
    });
  } catch (error) {
    // eslint-disable-next-line no-console
    console.error(error);

    createAlert({
      message: s__(
        'WebIdeOAuthCallback|An error occurred while authorizing access to the GitLab Web IDE. For more information, see the developer console.',
      ),
      dismissible: false,
      containerSelector: '.alert-wrapper',
      primaryButton: {
        text: __('Close'),
        clickHandler: () => window.close(),
      },
    });
  }
};
