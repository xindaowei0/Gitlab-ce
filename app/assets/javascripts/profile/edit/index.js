import Vue from 'vue';
import { parseBoolean, convertObjectPropsToCamelCase } from '~/lib/utils/common_utils';
import ProfileEditApp from './components/profile_edit_app.vue';

export const initProfileEdit = () => {
  const mountEl = document.querySelector('.js-user-profile');

  if (!mountEl) return false;

  const {
    profilePath,
    userPath,
    currentEmoji,
    currentMessage,
    currentAvailability,
    defaultEmoji,
    currentClearStatusAfter,
    timezones,
    userTimezone,
    mainSettings,
    emailReadonly,
    emailHelpText,
    usernameHelpText,
    usernameReadonly,
    passwordAutomaticallySet,
    ldapUser,
    ...provides
  } = mountEl.dataset;

  return new Vue({
    el: mountEl,
    name: 'ProfileEditRoot',
    provide: {
      ...provides,
      currentEmoji,
      currentMessage,
      currentAvailability,
      defaultEmoji,
      currentClearStatusAfter,
      hasAvatar: parseBoolean(provides.hasAvatar),
      gravatarEnabled: parseBoolean(provides.gravatarEnabled),
      gravatarLink: JSON.parse(provides.gravatarLink),
      timezones: JSON.parse(timezones),
      userTimezone,
      mainSettings: convertObjectPropsToCamelCase(JSON.parse(mainSettings)),
      emailReadonly: parseBoolean(emailReadonly),
      usernameReadonly: parseBoolean(usernameReadonly),
      passwordAutomaticallySet: parseBoolean(passwordAutomaticallySet),
      ldapUser: parseBoolean(ldapUser),
      emailHelpText,
      usernameHelpText,
    },
    render(createElement) {
      return createElement(ProfileEditApp, {
        props: {
          profilePath,
          userPath,
        },
      });
    },
  });
};
