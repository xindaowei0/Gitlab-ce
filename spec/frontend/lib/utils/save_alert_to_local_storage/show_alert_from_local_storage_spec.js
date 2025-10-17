import AccessorUtilities from '~/lib/utils/accessor';
import * as Sentry from '~/sentry/sentry_browser_wrapper';
import { showAlertFromLocalStorage } from '~/lib/utils/save_alert_to_local_storage/show_alert_from_local_storage';
import { useLocalStorageSpy } from 'helpers/local_storage_helper';
import { createAlert } from '~/alert';

jest.mock('~/alert');
jest.mock('~/sentry/sentry_browser_wrapper');

const mockStorageKey = 'test-storage-key';

describe('showAlertFromLocalStorage', () => {
  useLocalStorageSpy();

  beforeEach(() => {
    jest.spyOn(AccessorUtilities, 'canUseLocalStorage').mockReturnValue(true);
  });

  it('retrieves message from local storage and displays it', async () => {
    const mockAlert = { message: 'Message!' };

    localStorage.getItem.mockReturnValueOnce(JSON.stringify(mockAlert));

    await showAlertFromLocalStorage(mockStorageKey);

    expect(localStorage.getItem).toHaveBeenCalledWith(mockStorageKey);
    expect(createAlert).toHaveBeenCalledTimes(1);
    expect(createAlert).toHaveBeenCalledWith(mockAlert);

    expect(localStorage.removeItem).toHaveBeenCalledTimes(1);
    expect(localStorage.removeItem).toHaveBeenCalledWith(mockStorageKey);
  });

  it('retrieves complex alert options from local storage and displays them', async () => {
    const complexAlert = {
      message: 'Your changes have been committed successfully.',
      variant: 'success',
      renderMessageHTML: true,
    };

    localStorage.getItem.mockReturnValueOnce(JSON.stringify(complexAlert));

    await showAlertFromLocalStorage(mockStorageKey);

    expect(createAlert).toHaveBeenCalledTimes(1);
    expect(createAlert).toHaveBeenCalledWith(complexAlert);

    expect(localStorage.removeItem).toHaveBeenCalledTimes(1);
    expect(localStorage.removeItem).toHaveBeenCalledWith(mockStorageKey);
  });

  it.each(['not a json string', null])('does not fail when stored message is %o', async (item) => {
    localStorage.getItem.mockReturnValueOnce(item);

    await showAlertFromLocalStorage(mockStorageKey);

    expect(createAlert).not.toHaveBeenCalled();

    expect(localStorage.removeItem).toHaveBeenCalledTimes(1);
    expect(localStorage.removeItem).toHaveBeenCalledWith(mockStorageKey);
  });

  it('does not show alert when localStorage is not available', async () => {
    jest.spyOn(AccessorUtilities, 'canUseLocalStorage').mockReturnValue(false);

    await showAlertFromLocalStorage(mockStorageKey);

    expect(localStorage.getItem).not.toHaveBeenCalled();
    expect(createAlert).not.toHaveBeenCalled();
    expect(localStorage.removeItem).not.toHaveBeenCalled();
  });

  it('removes item from localStorage even when no alert is stored', async () => {
    localStorage.getItem.mockReturnValueOnce(null);

    await showAlertFromLocalStorage(mockStorageKey);

    expect(createAlert).not.toHaveBeenCalled();
    expect(localStorage.removeItem).toHaveBeenCalledTimes(1);
    expect(localStorage.removeItem).toHaveBeenCalledWith(mockStorageKey);
  });

  it('handles JSON parsing errors gracefully and logs error to Sentry by default', async () => {
    localStorage.getItem.mockReturnValueOnce('invalid json {');

    await showAlertFromLocalStorage(mockStorageKey);

    expect(createAlert).not.toHaveBeenCalled();
    expect(localStorage.removeItem).toHaveBeenCalledTimes(1);
    expect(localStorage.removeItem).toHaveBeenCalledWith(mockStorageKey);
    expect(Sentry.captureException).toHaveBeenCalledWith(expect.any(Error));
  });

  it('handles JSON parsing errors gracefully without Sentry when useSentry is false', async () => {
    localStorage.getItem.mockReturnValueOnce('invalid json {');

    await showAlertFromLocalStorage(mockStorageKey, { useSentry: false });

    expect(createAlert).not.toHaveBeenCalled();
    expect(localStorage.removeItem).toHaveBeenCalledTimes(1);
    expect(localStorage.removeItem).toHaveBeenCalledWith(mockStorageKey);
    expect(Sentry.captureException).not.toHaveBeenCalled();
  });

  it('works with different storage keys', async () => {
    const firstKey = 'first-key';
    const secondKey = 'second-key';
    const firstAlert = { message: 'First message' };
    const secondAlert = { message: 'Second message' };

    localStorage.getItem.mockReturnValueOnce(JSON.stringify(firstAlert));
    await showAlertFromLocalStorage(firstKey);

    localStorage.getItem.mockReturnValueOnce(JSON.stringify(secondAlert));
    await showAlertFromLocalStorage(secondKey);

    expect(localStorage.getItem).toHaveBeenNthCalledWith(1, firstKey);
    expect(localStorage.getItem).toHaveBeenNthCalledWith(2, secondKey);
    expect(createAlert).toHaveBeenNthCalledWith(1, firstAlert);
    expect(createAlert).toHaveBeenNthCalledWith(2, secondAlert);
    expect(localStorage.removeItem).toHaveBeenNthCalledWith(1, firstKey);
    expect(localStorage.removeItem).toHaveBeenNthCalledWith(2, secondKey);
  });

  describe('Sentry configuration', () => {
    it('uses Sentry by default when useSentry option is not provided', async () => {
      localStorage.getItem.mockReturnValueOnce('invalid json {');

      await showAlertFromLocalStorage(mockStorageKey);

      expect(Sentry.captureException).toHaveBeenCalledWith(expect.any(Error));
    });

    it('uses Sentry when useSentry is explicitly set to true', async () => {
      localStorage.getItem.mockReturnValueOnce('invalid json {');

      await showAlertFromLocalStorage(mockStorageKey, { useSentry: true });

      expect(Sentry.captureException).toHaveBeenCalledWith(expect.any(Error));
    });

    it('does not use Sentry when useSentry is set to false', async () => {
      localStorage.getItem.mockReturnValueOnce('invalid json {');

      await showAlertFromLocalStorage(mockStorageKey, { useSentry: false });

      expect(Sentry.captureException).not.toHaveBeenCalled();
    });
  });
});
