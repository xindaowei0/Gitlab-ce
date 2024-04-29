import { setCookie } from '~/lib/utils/common_utils';
import axios from '~/lib/utils/axios_utils';
import { buildApiUrl } from '~/api/api_utils';
import * as Sentry from '~/sentry/sentry_browser_wrapper';

const DISMISSAL_PATH = '/-/users/broadcast_message_dismissals';

const dismissUserBroadcastMessage = (id) => {
  return axios.post(buildApiUrl(DISMISSAL_PATH), { broadcast_message_id: id });
};

const handleOnDismiss = ({ currentTarget }) => {
  currentTarget.removeEventListener('click', handleOnDismiss);
  const {
    dataset: { id, expireDate },
  } = currentTarget;

  setCookie(`hide_broadcast_message_${id}`, true, { expires: new Date(expireDate) });

  // Create db record to persist dismissal
  dismissUserBroadcastMessage(id).catch((e) => Sentry.captureException(e));

  const notification = document.querySelector(`.js-broadcast-notification-${id}`);
  notification.parentNode.removeChild(notification);
};

export default () => {
  document
    .querySelectorAll('.js-dismiss-current-broadcast-notification')
    .forEach((dismissButton) => dismissButton.addEventListener('click', handleOnDismiss));
};
