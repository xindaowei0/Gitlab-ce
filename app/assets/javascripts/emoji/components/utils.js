import { chunk, memoize, uniq } from 'lodash';
import { getCookie, removeCookie } from '~/lib/utils/common_utils';
import { initEmojiMap, getEmojiCategoryMap, getAllEmoji, getEmojisForCategory } from '~/emoji';
import createDefaultClient from '~/lib/graphql';
import getFrequentlyUsedEmojisQuery from '../graphql/frequently_used_emojis.graphql';
import updateFrequentlyUsedEmojisMutation from '../graphql/update_frequently_used_emojis.graphql';
import {
  EMOJIS_PER_ROW,
  EMOJI_ROW_HEIGHT,
  CATEGORY_ROW_HEIGHT,
  FREQUENTLY_USED_KEY,
  FREQUENTLY_USED_EMOJIS_STORAGE_KEY,
} from '../constants';

export const generateCategoryHeight = (emojisLength) =>
  emojisLength * EMOJI_ROW_HEIGHT + CATEGORY_ROW_HEIGHT;

const apolloClient = createDefaultClient();

/**
 * Helper function to transition legacy cookie-based emoji storage to localStorage.
 * Sets localStorage to the value of the cookie and removes the cookie.
 */
const swapCookieToLocalStorage = () => {
  const cookieContent = getCookie(FREQUENTLY_USED_EMOJIS_STORAGE_KEY);
  localStorage.setItem(FREQUENTLY_USED_EMOJIS_STORAGE_KEY, cookieContent);
  removeCookie(FREQUENTLY_USED_EMOJIS_STORAGE_KEY);
};

const getLocalStorageEmojis = () => {
  let savedEmojis = localStorage.getItem(FREQUENTLY_USED_EMOJIS_STORAGE_KEY) || '';

  if (!savedEmojis) {
    const savedEmojisfromCookie = getCookie(FREQUENTLY_USED_EMOJIS_STORAGE_KEY);
    if (savedEmojisfromCookie) {
      savedEmojis = savedEmojisfromCookie;
      swapCookieToLocalStorage();
    }
  }

  return savedEmojis;
};

export const getFrequentlyUsedEmojis = async () => {
  const { data } = await apolloClient
    .query({
      query: getFrequentlyUsedEmojisQuery,
      fetchPolicy: 'cache-first',
    })
    .catch(() => ({ data: null }));

  let savedEmojis = '';

  if (data?.currentUser?.userPreferences?.frequentlyUsedEmojis) {
    savedEmojis = data.currentUser.userPreferences.frequentlyUsedEmojis;
  } else {
    savedEmojis = getLocalStorageEmojis();

    if (savedEmojis) {
      apolloClient
        .mutate({
          mutation: updateFrequentlyUsedEmojisMutation,
          variables: { frequentlyUsedEmojis: savedEmojis },
        })
        .then(() => {
          localStorage.removeItem(FREQUENTLY_USED_EMOJIS_STORAGE_KEY);
        })
        .catch(() => {});
    }
  }

  if (!savedEmojis) {
    return null;
  }

  const customEmoji = await getEmojisForCategory('custom');
  const possibleEmojiNames = [...customEmoji.map((e) => e.name), ...getAllEmoji().map((e) => e.n)];

  const emojis = chunk(
    uniq(savedEmojis.split(',')).filter((name) => possibleEmojiNames.includes(name)),
    9,
  );

  return {
    frequently_used: {
      emojis,
      top: 0,
      height: generateCategoryHeight(emojis.length),
    },
  };
};

export const addToFrequentlyUsed = (emoji) => {
  let emojiString = emoji;
  const localStorageEmojis = getLocalStorageEmojis();

  if (localStorageEmojis) {
    const localEmojiList = localStorageEmojis.split(',').filter((e) => e);
    const updatedList = uniq([emoji, ...localEmojiList]);
    emojiString = updatedList.join(',');
  }

  apolloClient
    .mutate({
      mutation: updateFrequentlyUsedEmojisMutation,
      variables: { frequentlyUsedEmojis: emojiString },
      refetchQueries: [
        {
          query: getFrequentlyUsedEmojisQuery,
        },
      ],
      awaitRefetchQueries: true,
    })
    .then(() => {
      localStorage.removeItem(FREQUENTLY_USED_EMOJIS_STORAGE_KEY);
      removeCookie(FREQUENTLY_USED_EMOJIS_STORAGE_KEY);
    })
    .catch(() => {
      localStorage.setItem(FREQUENTLY_USED_EMOJIS_STORAGE_KEY, emojiString);
    });
};

export const hasFrequentlyUsedEmojis = async () => (await getFrequentlyUsedEmojis()) !== null;

const staticCategoriesCache = memoize(async () => {
  await initEmojiMap();
  return getEmojiCategoryMap();
});

export const getEmojiCategories = async () => {
  const categories = await staticCategoriesCache();
  const frequentlyUsedEmojis = await getFrequentlyUsedEmojis();
  let top = frequentlyUsedEmojis
    ? frequentlyUsedEmojis.frequently_used.top + frequentlyUsedEmojis.frequently_used.height
    : 0;

  return Object.freeze(
    Object.keys(categories)
      .filter((c) => c !== FREQUENTLY_USED_KEY && categories[c].length)
      .reduce((acc, category) => {
        const emojis = chunk(categories[category], EMOJIS_PER_ROW);
        const height = generateCategoryHeight(emojis.length);
        const newAcc = {
          ...acc,
          [category]: { emojis, height, top },
        };
        top += height;

        return newAcc;
      }, frequentlyUsedEmojis || {}),
  );
};
