import MockAdapter from 'axios-mock-adapter';
import Cookies from '~/lib/utils/cookies';
import { setHTMLFixture, resetHTMLFixture } from 'helpers/fixtures';
import initBroadcastNotifications from '~/broadcast_notification';
import axios from '~/lib/utils/axios_utils';
import waitForPromises from 'helpers/wait_for_promises';

describe('broadcast message on dismiss', () => {
  const dismiss = () => {
    const button = document.querySelector('.js-dismiss-current-broadcast-notification');
    button.click();
  };
  const endsAt = '2020-01-01T00:00:00Z';
  const messageId = '1';
  let mockAxios;

  beforeEach(() => {
    setHTMLFixture(`
    <div class="js-broadcast-notification-${messageId}">
      <button class="js-dismiss-current-broadcast-notification" data-id="${messageId}" data-expire-date="${endsAt}"></button>
    </div>
    `);

    mockAxios = new MockAdapter(axios);

    initBroadcastNotifications();
  });

  afterEach(() => {
    resetHTMLFixture();
    mockAxios.restore();
  });

  it('removes broadcast message', () => {
    dismiss();

    expect(document.querySelector(`.js-broadcast-notification-${messageId}`)).toBeNull();
  });

  it('calls Cookies.set', () => {
    jest.spyOn(Cookies, 'set');
    dismiss();

    expect(Cookies.set).toHaveBeenCalledWith(`hide_broadcast_message_${messageId}`, true, {
      expires: new Date(endsAt),
      secure: false,
    });
  });

  it('calls broadcast_message_dismissal endpoint with message id', async () => {
    dismiss();

    await waitForPromises();

    expect(mockAxios.history.post).toHaveLength(1);
    expect(mockAxios.history.post[0].data).toBe(
      JSON.stringify({ broadcast_message_id: messageId }),
    );
  });
});
