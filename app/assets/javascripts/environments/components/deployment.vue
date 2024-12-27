<!-- eslint-disable vue/multi-word-component-names -->
<script>
import { GlIcon, GlLink, GlTooltipDirective as GlTooltip, GlTruncate } from '@gitlab/ui';
import { __, s__ } from '~/locale';
import { localeDateFormat } from '~/lib/utils/datetime/locale_dateformat';
import Commit from './commit.vue';

export default {
  components: {
    Commit,
    GlIcon,
    GlLink,
    GlTruncate,
  },
  directives: {
    GlTooltip,
  },
  props: {
    deployment: {
      type: Object,
      required: true,
    },
    latest: {
      type: Boolean,
      default: false,
      required: false,
    },
  },
  computed: {
    isTag() {
      return this.deployment?.tag;
    },
    shortSha() {
      return this.commit?.shortId;
    },
    deploymentTime() {
      return this.deployment?.deployedAt || this.deployment?.createdAt;
    },
    displayTime() {
      if (!this.deploymentTime) return null;
      const dateTime = new Date(this.deploymentTime);
      return localeDateFormat.asDateTimeFull.format(dateTime);
    },
    createdAt() {
      return this.deployment?.createdAt;
    },
    commit() {
      return this.deployment?.commit;
    },
    commitPath() {
      return this.commit?.commitPath;
    },
    user() {
      return this.deployment?.user;
    },
    username() {
      return `@${this.user.username}`;
    },
    userPath() {
      return this.user?.path;
    },
    deployable() {
      return this.deployment?.deployable;
    },
    ref() {
      return this.deployment?.ref;
    },
    refName() {
      return this.ref?.name;
    },
    refPath() {
      return this.ref?.refPath;
    },
  },
  i18n: {
    copyButton: __('Copy commit SHA'),
    commitSha: __('Commit SHA'),
    tag: s__('Deployment|Tag'),
    triggerer: s__('Deployment|Triggerer'),
  },
};
</script>
<template>
  <div>
    <commit v-if="commit" :commit="commit" />
    <div class="gl-flex gl-flex-wrap gl-items-center gl-gap-x-3">
      <div
        v-if="shortSha"
        data-testid="deployment-commit-sha"
        class="gl-flex gl-items-center gl-font-monospace"
      >
        <gl-icon ref="deployment-commit-icon" name="commit" class="gl-mr-2" />
        <gl-link v-gl-tooltip :title="$options.i18n.commitSha" :href="commitPath">
          {{ shortSha }}
        </gl-link>
      </div>
      <div
        v-if="isTag"
        data-testid="deployment-tag"
        class="gl-flex gl-items-center gl-font-monospace"
      >
        <gl-icon ref="deployment-tag-icon" name="tag" class="gl-mr-2" />
        <gl-link v-gl-tooltip :title="$options.i18n.tag" :href="refPath">
          {{ refName }}
        </gl-link>
      </div>
      <div
        v-if="displayTime"
        class="gl-flex gl-w-full gl-items-center"
        data-testid="deployment-timestamp"
      >
        <gl-icon name="calendar" class="gl-mr-2" />
        <gl-truncate
          class="gl-mr-2 gl-whitespace-nowrap gl-align-middle gl-text-sm gl-text-subtle"
          :text="displayTime"
        >
          {{ displayTime }}
        </gl-truncate>
      </div>
    </div>
    <div class="gl-mt-3"><slot name="approval"></slot></div>
  </div>
</template>
