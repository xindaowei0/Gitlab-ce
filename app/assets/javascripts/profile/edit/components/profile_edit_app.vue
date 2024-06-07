<script>
import { nextTick } from 'vue';
import { GlForm, GlButton, GlFormGroup } from '@gitlab/ui';
import { VARIANT_DANGER, VARIANT_INFO, createAlert } from '~/alert';
import axios from '~/lib/utils/axios_utils';
import { convertObjectPropsToSnakeCase } from '~/lib/utils/common_utils';
import { BV_SHOW_MODAL, BV_HIDE_MODAL } from '~/lib/utils/constants';
import SetStatusForm from '~/set_status_modal/set_status_form.vue';
import SettingsBlock from '~/packages_and_registries/shared/components/settings_block.vue';
import TimezoneDropdown from '~/vue_shared/components/timezone_dropdown/timezone_dropdown.vue';
import PasswordPromptModal from '~/profile/password_prompt/password_prompt_modal.vue';
import { isUserBusy, computedClearStatusAfterValue } from '~/set_status_modal/utils';
import { AVAILABILITY_STATUS } from '~/set_status_modal/constants';

import { i18n, statusI18n, timezoneI18n, mainSettingsI18n } from '../constants';
import UserAvatar from './user_avatar.vue';
import MainSettings from './main_settings.vue';

export default {
  components: {
    UserAvatar,
    GlForm,
    GlFormGroup,
    GlButton,
    SettingsBlock,
    SetStatusForm,
    TimezoneDropdown,
    MainSettings,
    PasswordPromptModal,
  },
  inject: [
    'currentEmoji',
    'currentMessage',
    'currentAvailability',
    'defaultEmoji',
    'currentClearStatusAfter',
    'timezones',
    'userTimezone',
    'passwordAutomaticallySet',
    'ldapUser',
  ],
  props: {
    profilePath: {
      type: String,
      required: true,
    },
    userPath: {
      type: String,
      required: true,
    },
  },
  data() {
    return {
      uploadingProfile: false,
      avatarBlob: null,
      status: {
        emoji: this.currentEmoji,
        message: this.currentMessage,
        availability: isUserBusy(this.currentAvailability),
        clearStatusAfter: null,
      },
      timezone: this.userTimezone,
      emailChanged: false,
      mainSettings: {},
    };
  },
  computed: {
    shouldIncludeClearStatusAfterInApiRequest() {
      return this.status.clearStatusAfter !== null;
    },
    clearStatusAfterApiRequestValue() {
      return computedClearStatusAfterValue(this.status.clearStatusAfter);
    },
    submitButtonDisabled() {
      const { email, name } = this.mainSettings;

      return !email || !name || this.uploadingProfile;
    },
  },
  methods: {
    onSubmit() {
      // Check if the users email has been modified.
      // If true, prompt a password modal for confirmation.
      // After validated the password, proceed.
      // Check if there were any invalid fields included.
      // If no, proceed with the form submission.
      if (this.passwordAutomaticallySet || !this.emailChanged) {
        this.doSubmit();
      } else {
        this.$root.$emit(BV_SHOW_MODAL, 'password-prompt-modal');
      }
    },
    handleConfirmPassword(password) {
      this.mainSettings.validationPassword = password;
      this.doSubmit();
    },
    async doSubmit() {
      // TODO: Do validation before organizing data.
      this.uploadingProfile = true;
      const formData = new FormData();

      // Setting up status data
      const statusFieldNameBase = 'user[status]';
      formData.append(`${statusFieldNameBase}[emoji]`, this.status.emoji);
      formData.append(`${statusFieldNameBase}[message]`, this.status.message);
      formData.append(
        `${statusFieldNameBase}[availability]`,
        this.status.availability ? AVAILABILITY_STATUS.BUSY : AVAILABILITY_STATUS.NOT_SET,
      );

      if (this.shouldIncludeClearStatusAfterInApiRequest) {
        formData.append(
          `${statusFieldNameBase}[clear_status_after]`,
          this.clearStatusAfterApiRequestValue,
        );
      }

      if (this.avatarBlob) {
        formData.append('user[avatar]', this.avatarBlob, 'avatar.png');
      }

      formData.append('user[timezone]', this.timezone);

      Object.entries(convertObjectPropsToSnakeCase(this.mainSettings)).forEach(([field, value]) => {
        formData.append(`user[${field}]`, value);
      });

      try {
        const { data } = await axios.put(this.profilePath, formData);

        if (this.avatarBlob) {
          this.syncHeaderAvatars();
        }
        createAlert({
          message: data.message,
          variant: data.status === 'error' ? VARIANT_DANGER : VARIANT_INFO,
        });

        nextTick(() => {
          window.scrollTo(0, 0);
          this.uploadingProfile = false;
        });
      } catch (e) {
        createAlert({
          message: e.message,
          variant: VARIANT_DANGER,
        });
        this.updateProfileSettings = false;
      } finally {
        this.$root.$emit(BV_HIDE_MODAL, 'password-prompt-modal');
      }
    },
    syncHeaderAvatars() {
      document.dispatchEvent(
        new CustomEvent('userAvatar:update', {
          detail: { url: URL.createObjectURL(this.avatarBlob) },
        }),
      );
    },
    onBlobChange(blob) {
      this.avatarBlob = blob;
    },
    onMessageInput(value) {
      this.status.message = value;
    },
    onEmojiClick(emoji) {
      this.status.emoji = emoji;
    },
    onClearStatusAfterClick(after) {
      this.status.clearStatusAfter = after;
    },
    onAvailabilityInput(value) {
      this.status.availability = value;
    },
    onTimezoneInput(selectedTimezone) {
      this.timezone = selectedTimezone.identifier || '';
    },
    onMainSettingsChange(settings) {
      this.mainSettings = settings;
    },
  },
  i18n: {
    ...i18n,
    ...statusI18n,
    ...timezoneI18n,
    ...mainSettingsI18n,
  },
};
</script>

<template>
  <gl-form class="edit-user" @submit.prevent="onSubmit">
    <user-avatar @blob-change="onBlobChange" />
    <settings-block class="js-search-settings-section">
      <template #title>{{ $options.i18n.setStatusTitle }}</template>
      <template #description>{{ $options.i18n.setStatusDescription }}</template>
      <div class="gl-max-w-80">
        <set-status-form
          :default-emoji="defaultEmoji"
          :emoji="status.emoji"
          :message="status.message"
          :availability="status.availability"
          :clear-status-after="status.clearStatusAfter"
          :current-clear-status-after="currentClearStatusAfter"
          @message-input="onMessageInput"
          @emoji-click="onEmojiClick"
          @clear-status-after-click="onClearStatusAfterClick"
          @availability-input="onAvailabilityInput"
        />
      </div>
    </settings-block>
    <settings-block class="js-search-settings-section">
      <template #title>{{ $options.i18n.setTimezoneTitle }}</template>
      <template #description>{{ $options.i18n.setTimezoneDescription }}</template>
      <gl-form-group :label="__('Timezone')" class="gl-md-form-input-lg">
        <timezone-dropdown :value="timezone" :timezone-data="timezones" @input="onTimezoneInput" />
      </gl-form-group>
    </settings-block>
    <settings-block class="js-search-settings-section gl-pt-6 gl-border-t">
      <template #title>{{ $options.i18n.mainSettingsTitle }}</template>
      <template #description>
        {{ $options.i18n.mainSettingsDescription }}
        <template v-if="ldapUser">
          {{ $options.i18n.mainSettingsLdapDescription }}
        </template>
      </template>
      <main-settings @change="onMainSettingsChange" @email-change="emailChanged = $event" />
      <password-prompt-modal :handle-confirm-password="handleConfirmPassword" />
    </settings-block>
    <!-- TODO: to implement profile editing form fields -->
    <!-- It will be implemented in the upcoming MRs -->
    <!-- Related issue: https://gitlab.com/gitlab-org/gitlab/-/issues/389918 -->
    <div class="js-hide-when-nothing-matches-search gl-border-t gl-py-6">
      <gl-button
        :disabled="submitButtonDisabled"
        variant="confirm"
        type="submit"
        class="gl-mr-3 js-no-auto-disable"
        data-testid="submit-edit-button"
      >
        {{ $options.i18n.updateProfileSettings }}
      </gl-button>
      <gl-button :href="userPath" data-testid="cancel-edit-button">
        {{ $options.i18n.cancel }}
      </gl-button>
    </div>
  </gl-form>
</template>
