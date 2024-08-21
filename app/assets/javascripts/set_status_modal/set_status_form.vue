<script>
import {
  GlButton,
  GlDatepicker,
  GlTooltipDirective,
  GlIcon,
  GlFormCheckbox,
  GlFormInput,
  GlFormInputGroup,
  GlCollapsibleListbox,
  GlFormGroup,
} from '@gitlab/ui';
import $ from 'jquery';
import SafeHtml from '~/vue_shared/directives/safe_html';
import GfmAutoComplete from 'ee_else_ce/gfm_auto_complete';
import * as Emoji from '~/emoji';
import { s__ } from '~/locale';
import { cloneDate, nSecondsAfter, isToday, localeDateFormat } from '~/lib/utils/datetime_utility';
import { TIME_RANGES_WITH_NEVER, AVAILABILITY_STATUS, NEVER_TIME_RANGE } from './constants';

const CUSTOM_LABEL = s__('SetStatusModal|Custom...');

const CUSTOM_OPTION = { text: CUSTOM_LABEL, value: 'custom' };
const CUSTOM_EMIT = { name: 'custom' };

export default {
  components: {
    GlButton,
    GlDatepicker,
    GlIcon,
    GlFormCheckbox,
    GlFormInput,
    GlFormInputGroup,
    GlCollapsibleListbox,
    GlFormGroup,
    EmojiPicker: () => import('~/emoji/components/picker.vue'),
  },
  directives: {
    GlTooltip: GlTooltipDirective,
    SafeHtml,
  },
  props: {
    defaultEmoji: {
      type: String,
      required: false,
      default: '',
    },
    emoji: {
      type: String,
      required: true,
    },
    message: {
      type: String,
      required: true,
    },
    availability: {
      type: Boolean,
      required: true,
    },
    clearStatusAfter: {
      type: Object,
      required: false,
      default: null,
    },
    currentClearStatusAfter: {
      type: String,
      required: false,
      default: '',
    },
    customDateError: {
      type: Boolean,
      required: false,
      default: false,
    },
  },
  data() {
    return {
      defaultEmojiTag: '',
      emojiTag: '',
      customDate: null,
      customDateMin: new Date(),
    };
  },
  computed: {
    isCustomEmoji() {
      return this.emoji !== this.defaultEmoji;
    },
    isDirty() {
      return Boolean(this.message.length || this.isCustomEmoji);
    },
    noEmoji() {
      return this.emojiTag === '';
    },
    clearStatusAfterValue() {
      return this.clearStatusAfter?.name;
    },
    clearStatusAfterDropdownText() {
      if (this.clearStatusAfter === null && this.currentClearStatusAfter.length) {
        return this.formatClearStatusAfterDate(new Date(this.currentClearStatusAfter));
      }

      if (this.clearStatusAfter?.duration?.seconds) {
        const clearStatusAfterDate = nSecondsAfter(
          cloneDate(),
          this.clearStatusAfter.duration.seconds,
        );
        return this.formatClearStatusAfterDate(clearStatusAfterDate);
      }

      if (this.isCustomClearAfter) {
        return this.$options.i18n.customLabel;
      }

      return NEVER_TIME_RANGE.label;
    },
    isCustomClearAfter() {
      return this.clearStatusAfter === CUSTOM_EMIT;
    },
    customClearAfter() {
      if (this.customDate) {
        return this.formatClearStatusAfterDate(this.customDate);
      }
      return '';
    },
    clearStatusAfterDropdownItems() {
      return [
        ...TIME_RANGES_WITH_NEVER.map((item) => ({ text: item.label, value: item.name })),
        CUSTOM_OPTION,
      ];
    },
  },
  watch: {
    customDate(newCustomDate) {
      if (newCustomDate !== null) {
        this.onChooseCustomDate(newCustomDate);
        this.$emit('custom-date-change', true);
      }
    },
    isCustomClearAfter(newCustomClearAfter) {
      if (newCustomClearAfter === false) {
        this.$emit('custom-date-change', false);
      }
    },
    clearStatusAfter(newClearStatusAfter) {
      if (newClearStatusAfter === CUSTOM_EMIT) {
        this.customDate = null;
      }
    },
  },
  mounted() {
    this.setupEmojiListAndAutocomplete();
  },
  methods: {
    onClearStatusAfterValueChange(value) {
      if (value !== 'custom') {
        const selectedValue = TIME_RANGES_WITH_NEVER.find((i) => i.name === value);
        this.$emit('clear-status-after-click', selectedValue);
      } else {
        this.$emit('clear-status-after-click', CUSTOM_EMIT);
      }
    },
    onChooseCustomDate(newCustomDate) {
      const seconds = Math.round(Math.abs(new Date().getTime() - newCustomDate.getTime()) / 1000);

      const selectedValue = {
        label: this.customClearAfter,
        duration: { seconds },
      };

      this.$emit('clear-status-after-click', selectedValue);
    },
    onClearCustomDate() {
      this.customDate = null;
      this.$emit('clear-status-after-click', CUSTOM_EMIT);
    },
    async setupEmojiListAndAutocomplete() {
      const emojiAutocomplete = new GfmAutoComplete();
      emojiAutocomplete.setup($(this.$refs.statusMessageField.$el), { emojis: true });

      if (this.emoji) {
        this.emojiTag = Emoji.glEmojiTag(this.emoji);
      }
      this.defaultEmojiTag = Emoji.glEmojiTag(this.defaultEmoji);

      this.setDefaultEmoji();
    },
    setDefaultEmoji() {
      const { emojiTag } = this;
      const hasStatusMessage = Boolean(this.message.length);
      if (hasStatusMessage && emojiTag) {
        return;
      }

      if (hasStatusMessage) {
        this.emojiTag = this.defaultEmojiTag;
      } else if (emojiTag === this.defaultEmojiTag) {
        this.clearEmoji();
      }
    },
    handleEmojiClick(emoji) {
      this.$emit('emoji-click', emoji);

      this.emojiTag = Emoji.glEmojiTag(emoji);
    },
    clearEmoji() {
      if (this.emojiTag) {
        this.emojiTag = '';
      }
    },
    clearStatusInputs() {
      this.$emit('emoji-click', '');
      this.$emit('message-input', '');
      this.clearEmoji();
    },
    formatClearStatusAfterDate(date) {
      if (isToday(date)) {
        return localeDateFormat.asTime.format(date);
      }

      return localeDateFormat.asDateTime.format(date);
    },
  },
  TIME_RANGES_WITH_NEVER,
  AVAILABILITY_STATUS,
  safeHtmlConfig: { ADD_TAGS: ['gl-emoji'] },
  i18n: {
    statusMessagePlaceholder: s__(`SetStatusModal|What's your status?`),
    clearStatusButtonLabel: s__('SetStatusModal|Clear status'),
    availabilityCheckboxLabel: s__('SetStatusModal|Set yourself as busy'),
    availabilityCheckboxHelpText: s__(
      'SetStatusModal|Displays that you are busy or not able to respond',
    ),
    clearStatusAfterDropdownLabel: s__('SetStatusModal|Clear status after'),
    clearStatusAfterMessage: s__('SetStatusModal|Your status resets on %{date}.'),
    customLabel: CUSTOM_LABEL,
    customClearAfterNotSelectedYetError: s__('SetStatusModal|Please select a custom date.'),
    customDateAriaLabel: s__('SetStatusModal|Select custom date'),
  },
};
</script>

<template>
  <div>
    <gl-form-input-group class="gl-mb-5">
      <gl-form-input
        ref="statusMessageField"
        :value="message"
        :placeholder="$options.i18n.statusMessagePlaceholder"
        @keyup="setDefaultEmoji"
        @input="$emit('message-input', $event)"
        @keyup.enter.prevent
      />
      <template #prepend>
        <emoji-picker
          dropdown-class="gl-h-full"
          toggle-class="btn emoji-menu-toggle-button gl-px-4! gl-rounded-top-right-none! gl-rounded-bottom-right-none! gl-h-7!"
          :right="false"
          @click="handleEmojiClick"
        >
          <template #button-content>
            <span v-if="noEmoji" class="gl-relative" data-testid="no-emoji-placeholder">
              <gl-icon name="slight-smile" class="award-control-icon-neutral" />
              <gl-icon name="smiley" class="award-control-icon-positive" />
              <gl-icon name="smile" class="award-control-icon-super-positive" />
            </span>
            <span v-else>
              <span
                v-safe-html:[$options.safeHtmlConfig]="emojiTag"
                data-testid="selected-emoji"
              ></span>
            </span>
          </template>
        </emoji-picker>
      </template>
      <template v-if="isDirty" #append>
        <gl-button
          v-gl-tooltip.bottom
          :title="$options.i18n.clearStatusButtonLabel"
          :aria-label="$options.i18n.clearStatusButtonLabel"
          icon="close"
          class="js-clear-user-status-button"
          @click="clearStatusInputs"
        />
      </template>
    </gl-form-input-group>

    <gl-form-checkbox
      :checked="availability"
      class="gl-mb-3"
      data-testid="user-availability-checkbox"
      @input="$emit('availability-input', $event)"
    >
      {{ $options.i18n.availabilityCheckboxLabel }}
      <template #help>
        {{ $options.i18n.availabilityCheckboxHelpText }}
      </template>
    </gl-form-checkbox>

    <div class="gl-display-flex gl-gap-2">
      <gl-form-group :label="$options.i18n.clearStatusAfterDropdownLabel" class="gl-mb-0">
        <gl-collapsible-listbox
          :selected="clearStatusAfterValue"
          :toggle-text="clearStatusAfterDropdownText"
          :items="clearStatusAfterDropdownItems"
          data-testid="clear-status-at-dropdown"
          @select="onClearStatusAfterValueChange"
        />
      </gl-form-group>
      <gl-form-group
        v-if="isCustomClearAfter"
        :aria-label="$options.i18n.customDateAriaLabel"
        label-for="custom-clear-after-date-input"
        class="gl-mt-5 gl-mb-0"
        :state="!customDateError"
        :invalid-feedback="$options.i18n.customClearAfterNotSelectedYetError"
      >
        <gl-datepicker
          v-if="isCustomClearAfter"
          v-model="customDate"
          input-id="custom-clear-after-date-input"
          input-name="custom-clear-after-date-input"
          data-testid="custom-clear-after-date-input"
          :min-date="customDateMin"
          show-clear-button
          :start-opened="customDate === null"
          @clear="onClearCustomDate"
        />
      </gl-form-group>
    </div>
  </div>
</template>
