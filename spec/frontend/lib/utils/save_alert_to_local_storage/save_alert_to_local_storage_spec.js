import AccessorUtilities from '~/lib/utils/accessor';
import { saveAlertToLocalStorage } from '~/lib/utils/save_alert_to_local_storage/save_alert_to_local_storage';
import { useLocalStorageSpy } from 'helpers/local_storage_helper';

const mockAlert = { message: 'Message!' };
const mockStorageKey = 'test-storage-key';

describe('saveAlertToLocalStorage', () => {
  useLocalStorageSpy();

  beforeEach(() => {
    jest.spyOn(AccessorUtilities, 'canUseLocalStorage').mockReturnValue(true);
  });

  it('saves message to local storage with provided key', () => {
    saveAlertToLocalStorage(mockAlert, mockStorageKey);

    expect(localStorage.setItem).toHaveBeenCalledTimes(1);
    expect(localStorage.setItem).toHaveBeenCalledWith(mockStorageKey, JSON.stringify(mockAlert));
  });

  it('does not save to local storage when localStorage is not available', () => {
    jest.spyOn(AccessorUtilities, 'canUseLocalStorage').mockReturnValue(false);

    saveAlertToLocalStorage(mockAlert, mockStorageKey);

    expect(localStorage.setItem).not.toHaveBeenCalled();
  });

  it('saves complex alert options to local storage', () => {
    const complexAlert = {
      message: 'Your changes have been committed successfully.',
      variant: 'success',
      renderMessageHTML: true,
    };

    saveAlertToLocalStorage(complexAlert, mockStorageKey);

    expect(localStorage.setItem).toHaveBeenCalledTimes(1);
    expect(localStorage.setItem).toHaveBeenCalledWith(mockStorageKey, JSON.stringify(complexAlert));
  });

  it('handles different storage keys correctly', () => {
    const firstKey = 'first-key';
    const secondKey = 'second-key';
    const firstAlert = { message: 'First message' };
    const secondAlert = { message: 'Second message' };

    saveAlertToLocalStorage(firstAlert, firstKey);
    saveAlertToLocalStorage(secondAlert, secondKey);

    expect(localStorage.setItem).toHaveBeenCalledTimes(2);
    expect(localStorage.setItem).toHaveBeenNthCalledWith(1, firstKey, JSON.stringify(firstAlert));
    expect(localStorage.setItem).toHaveBeenNthCalledWith(2, secondKey, JSON.stringify(secondAlert));
  });
});
