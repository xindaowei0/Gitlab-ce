import { initEmojiMock } from 'helpers/emoji';
import { getFrequentlyUsedEmojis, addToFrequentlyUsed } from '~/emoji/components/utils';
import { EMOJI_THUMBS_UP, EMOJI_THUMBS_DOWN } from '~/emoji/constants';
import createDefaultClient from '~/lib/graphql';
import waitForPromises from 'helpers/wait_for_promises';

jest.mock('~/lib/graphql', () => {
  let singleMockClient;
  return jest.fn(() => {
    if (!singleMockClient) {
      singleMockClient = {
        query: jest.fn().mockResolvedValue({ data: null }),
        mutate: jest.fn().mockResolvedValue({ data: {} }),
      };
    }
    return singleMockClient;
  });
});
jest.mock('~/lib/utils/common_utils', () => ({
  getCookie: jest.fn(),
  removeCookie: jest.fn(),
}));

const getMockedClient = () => createDefaultClient();

describe('getFrequentlyUsedEmojis', () => {
  beforeAll(async () => {
    await initEmojiMock();
  });

  beforeEach(() => {
    jest.clearAllMocks();
    const client = getMockedClient();
    client.query.mockReset();
    client.mutate.mockReset();
    client.query.mockResolvedValue({ data: null });
    client.mutate.mockResolvedValue({ data: {} });
    Storage.prototype.getItem = jest.fn(() => null);
  });

  it('returns null when no GraphQL data and no localStorage', async () => {
    getMockedClient().query.mockResolvedValue({
      data: { currentUser: { userPreferences: { frequentlyUsedEmojis: '' } } },
    });

    const result = await getFrequentlyUsedEmojis();

    expect(result).toBe(null);
  });

  it('returns frequently used emojis object from GraphQL', async () => {
    getMockedClient().query.mockResolvedValue({
      data: {
        currentUser: {
          userPreferences: { frequentlyUsedEmojis: `${EMOJI_THUMBS_UP},${EMOJI_THUMBS_DOWN}` },
        },
      },
    });

    const frequentlyUsed = await getFrequentlyUsedEmojis();

    expect(frequentlyUsed).toEqual({
      frequently_used: {
        emojis: [[EMOJI_THUMBS_UP, EMOJI_THUMBS_DOWN]],
        top: 0,
        height: 73,
      },
    });
  });

  it('falls back to localStorage when GraphQL fails', async () => {
    getMockedClient().query.mockRejectedValue(new Error('GraphQL error'));
    Storage.prototype.getItem = jest.fn(() => `${EMOJI_THUMBS_UP},${EMOJI_THUMBS_DOWN}`);

    const frequentlyUsed = await getFrequentlyUsedEmojis();

    expect(frequentlyUsed).toEqual({
      frequently_used: {
        emojis: [[EMOJI_THUMBS_UP, EMOJI_THUMBS_DOWN]],
        top: 0,
        height: 73,
      },
    });
  });

  it('only returns frequently used emojis that are in the possible emoji set', async () => {
    getMockedClient().query.mockResolvedValue({
      data: {
        currentUser: {
          userPreferences: { frequentlyUsedEmojis: `${EMOJI_THUMBS_UP},${EMOJI_THUMBS_DOWN},ack` },
        },
      },
    });

    const frequentlyUsed = await getFrequentlyUsedEmojis();

    expect(frequentlyUsed).toEqual({
      frequently_used: {
        emojis: [[EMOJI_THUMBS_UP, EMOJI_THUMBS_DOWN]],
        top: 0,
        height: 73,
      },
    });
  });
});

describe('addToFrequentlyUsed', () => {
  beforeEach(() => {
    jest.clearAllMocks();
    const client = getMockedClient();
    client.query.mockReset();
    client.mutate.mockReset();
    client.query.mockResolvedValue({ data: null });
    client.mutate.mockResolvedValue({ data: {} });
    Storage.prototype.getItem = jest.fn(() => null);
    Storage.prototype.setItem = jest.fn();
    Storage.prototype.removeItem = jest.fn();
  });

  it('calls GraphQL mutation with emoji when no localStorage', async () => {
    Storage.prototype.getItem = jest.fn(() => null);

    addToFrequentlyUsed(EMOJI_THUMBS_UP);

    await waitForPromises();

    expect(getMockedClient().mutate).toHaveBeenCalledWith({
      mutation: expect.any(Object),
      variables: { frequentlyUsedEmojis: EMOJI_THUMBS_UP },
      refetchQueries: expect.any(Array),
      awaitRefetchQueries: true,
    });
  });

  it('merges localStorage emojis with new emoji', async () => {
    Storage.prototype.getItem = jest.fn(() => EMOJI_THUMBS_DOWN);

    addToFrequentlyUsed(EMOJI_THUMBS_UP);

    await waitForPromises();

    expect(getMockedClient().mutate).toHaveBeenCalledWith({
      mutation: expect.any(Object),
      variables: { frequentlyUsedEmojis: `${EMOJI_THUMBS_UP},${EMOJI_THUMBS_DOWN}` },
      refetchQueries: expect.any(Array),
      awaitRefetchQueries: true,
    });
  });

  it('deduplicates emojis when adding existing emoji', async () => {
    Storage.prototype.getItem = jest.fn(() => EMOJI_THUMBS_UP);

    addToFrequentlyUsed(EMOJI_THUMBS_UP);

    await waitForPromises();

    expect(getMockedClient().mutate).toHaveBeenCalledWith({
      mutation: expect.any(Object),
      variables: { frequentlyUsedEmojis: EMOJI_THUMBS_UP },
      refetchQueries: expect.any(Array),
      awaitRefetchQueries: true,
    });
  });

  it('clears localStorage after successful mutation', async () => {
    Storage.prototype.getItem = jest.fn(() => EMOJI_THUMBS_DOWN);
    getMockedClient().mutate.mockResolvedValue({ data: {} });

    addToFrequentlyUsed(EMOJI_THUMBS_UP);

    await waitForPromises();

    expect(Storage.prototype.removeItem).toHaveBeenCalledWith('frequently_used_emojis');
  });

  it('falls back to localStorage when GraphQL mutation fails', async () => {
    Storage.prototype.getItem = jest.fn(() => null);
    getMockedClient().mutate.mockRejectedValue(new Error('GraphQL error'));

    addToFrequentlyUsed(EMOJI_THUMBS_UP);

    await waitForPromises();

    expect(Storage.prototype.setItem).toHaveBeenCalledWith(
      'frequently_used_emojis',
      EMOJI_THUMBS_UP,
    );
  });
});
