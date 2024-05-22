<script>
import { GlToggle, GlIcon, GlSprintf, GlLink } from '@gitlab/ui';
import glFeatureFlagsMixin from '~/vue_shared/mixins/gl_feature_flags_mixin';
import {
  REQUIRED_ICON,
  NOT_REQUIRED_ICON,
  REQUIRED_ICON_CLASS,
  NOT_REQUIRED_ICON_CLASS,
} from './constants';

export default {
  components: {
    GlToggle,
    GlIcon,
    GlSprintf,
    GlLink,
  },
  mixins: [glFeatureFlagsMixin()],
  inject: ['canEdit'],
  props: {
    dataTestId: {
      type: String,
      required: false,
      default: '',
    },
    label: {
      type: String,
      required: true,
    },
    description: {
      type: String,
      required: false,
      default: '',
    },
    descriptionLink: {
      type: String,
      required: false,
      default: '',
    },
    help: {
      type: String,
      required: false,
      default: '',
    },
    iconTitle: {
      type: String,
      required: false,
      default: '',
    },
    isProtected: {
      type: Boolean,
      required: true,
    },
  },
  computed: {
    iconName() {
      return this.isProtected ? REQUIRED_ICON : NOT_REQUIRED_ICON;
    },
    iconClass() {
      return this.isProtected ? REQUIRED_ICON_CLASS : NOT_REQUIRED_ICON_CLASS;
    },
    iconDataTestId() {
      // eslint-disable-next-line @gitlab/require-i18n-strings
      return this.dataTestId ? `${this.dataTestId}-icon` : '';
    },
    title() {
      return this.iconTitle ? this.iconTitle : this.label;
    },
    hasDescription() {
      return Boolean(this.description);
    },
  },
};
</script>

<template>
  <div v-if="glFeatures.editBranchRules && canEdit">
    <gl-toggle :label="label" :help="help" :value="isProtected" class="gl-mb-5">
      <template v-if="hasDescription" #description>
        <gl-sprintf :message="description">
          <template #link="{ content }">
            <gl-link :href="descriptionLink">{{ content }}</gl-link>
          </template>
        </gl-sprintf>
      </template>
    </gl-toggle>
  </div>
  <div v-else class="gl-mb-5">
    <div class="gl-display-flex gl-align-items-center">
      <gl-icon :data-testid="iconDataTestId" :size="14" :name="iconName" :class="iconClass" />
      <strong class="gl-ml-2">{{ title }}</strong>
    </div>
    <gl-sprintf v-if="hasDescription" :message="description">
      <template #link="{ content }">
        <gl-link :href="descriptionLink">{{ content }}</gl-link>
      </template>
    </gl-sprintf>
  </div>
</template>
