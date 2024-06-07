<script>
import { unescape } from 'lodash';
import { GlFormGroup, GlFormInput } from '@gitlab/ui';
import SafeHtml from '~/vue_shared/directives/safe_html';
import { s__ } from '~/locale';

export default {
  components: {
    GlFormGroup,
    GlFormInput,
  },
  directives: {
    SafeHtml,
  },
  inject: [
    'emailReadonly',
    'emailHelpText',
    'mainSettings',
    'usernameReadonly',
    'usernameHelpText',
  ],
  data() {
    return {
      settings: {
        ...this.mainSettings,
      },
    };
  },
  computed: {
    nameFieldDescription() {
      // since the help text might contain `"` `<` and `>`, we need to make sure it is rendered correctly
      return unescape(this.usernameHelpText);
    },
  },
  watch: {
    settings: {
      handler(val) {
        this.$emit('change', val);
      },
      deep: true,
      immediate: true,
    },
    'settings.email': {
      handler(val) {
        this.$emit('email-change', val.trim() !== this.mainSettings.email);
      },
    },
  },
  methods: {
    unescape,
  },
  i18n: {
    pronounsHelpText: s__('Profiles|Enter your pronouns to let people know how to refer to you.'),
    pronunciationHelpText: s__(
      'Profiles|Enter how your name is pronounced to help people address you correctly.',
    ),
    nameInvalidFeedback: s__('Profiles|Name cannot be empty'),
    emailInvalidFeedback: s__('Profiles|Email cannot be empty'),
  },
};
</script>

<template>
  <div>
    <gl-form-group
      :label="s__('Profiles|Full name')"
      :description="nameFieldDescription"
      :invalid-feedback="$options.i18n.nameInvalidFeedback"
      class="rspec-full-name gl-max-w-80"
    >
      <gl-form-input
        v-model="settings.name"
        required
        :readonly="usernameReadonly"
        :state="!!settings.name"
        data-testid="profile-edit-name"
      />
    </gl-form-group>

    <gl-form-group :label="s__('Profiles|User ID')">
      <gl-form-input
        readonly
        :value="settings.id"
        class="gl-md-form-input-lg"
        data-testid="profile-edit-id"
      />
    </gl-form-group>

    <gl-form-group :label="s__('Profiles|Pronouns')" :description="$options.i18n.pronounsHelpText">
      <gl-form-input
        v-model="settings.pronouns"
        class="gl-md-form-input-lg"
        data-testid="profile-edit-pronouns"
      />
    </gl-form-group>

    <gl-form-group
      :label="s__('Profiles|Pronunciation')"
      :description="$options.i18n.pronunciationHelpText"
    >
      <gl-form-input
        v-model="settings.pronunciation"
        class="gl-md-form-input-lg"
        data-testid="profile-edit-pronunciation"
      />
    </gl-form-group>

    <gl-form-group
      :label="s__('Profiles|Email')"
      required
      :invalid-feedback="$options.i18n.emailInvalidFeedback"
    >
      <gl-form-input
        v-model="settings.email"
        :readonly="emailReadonly"
        :state="!!settings.email"
        class="gl-md-form-input-lg"
        data-testid="profile-edit-email"
      />
      <template #description>
        <small v-safe-html="emailHelpText" class="form-text text-gl-muted" tabindex="-1"> </small>
      </template>
    </gl-form-group>
  </div>
</template>
