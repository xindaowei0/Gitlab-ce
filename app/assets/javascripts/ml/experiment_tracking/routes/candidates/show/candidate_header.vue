<script>
import { GlBadge, GlIcon, GlLink } from '@gitlab/ui';
import TimeAgoTooltip from '~/vue_shared/components/time_ago_tooltip.vue';
import timeagoMixin from '~/vue_shared/mixins/timeago';
import { s__, sprintf } from '~/locale';
import PageHeading from '~/vue_shared/components/page_heading.vue';
import DeleteButton from '~/ml/experiment_tracking/components/delete_button.vue';

export default {
  name: 'CandidateHeader',
  components: {
    DeleteButton,
    GlBadge,
    GlIcon,
    GlLink,
    PageHeading,
    TimeAgoTooltip,
  },
  mixins: [timeagoMixin],
  props: {
    info: {
      type: Object,
      required: true,
    },
  },
  computed: {
    title() {
      return sprintf(s__('MlExperimentTracking|Candidate %{id}'), { id: this.info.iid });
    },
    authorInfo() {
      return sprintf(s__('MlExperimentTracking|by %{author}'), { author: this.info.authorName });
    },
    statusVariant() {
      return this.$options.statusVariants[this.info.status];
    },
  },
  i18n: {
    DELETE_CANDIDATE_CONFIRMATION_MESSAGE: s__(
      'MlExperimentTracking|Deleting this candidate will delete the associated parameters, metrics, and metadata.',
    ),
    DELETE_CANDIDATE_PRIMARY_ACTION_LABEL: s__('MlExperimentTracking|Delete candidate'),
    DELETE_CANDIDATE_MODAL_TITLE: s__('MlExperimentTracking|Delete candidate?'),
  },
  statusVariants: {
    running: 'success',
    scheduled: 'info',
    finished: 'muted',
    failed: 'warning',
    killed: 'danger',
  },
};
</script>

<template>
  <div class="gl-flex gl-items-center gl-justify-between">
    <page-heading>
      <template #heading>
        <gl-link data-testid="experiment-link" :href="info.pathToExperiment">
          {{ info.experimentName }} /
        </gl-link>
        <span class="gl-inline-flex gl-items-center">
          {{ title }}
        </span>
      </template>
      <template #description>
        <div class="gl-flex-wrap gl-gap-x-2">
          <gl-badge :variant="statusVariant">
            <gl-icon name="issue-type-test-case" />
            {{ info.status }}
          </gl-badge>
          <time-ago-tooltip :time="info.createdAt" />
          <gl-link
            v-if="info.authorName"
            data-testid="author-link"
            class="js-user-link gl-font-bold !gl-text-subtle"
            :href="info.authorWebUrl"
          >
            <span class="sm:gl-inline">{{ authorInfo }}</span>
          </gl-link>
        </div>
      </template>
    </page-heading>

    <delete-button
      :delete-path="info.path"
      :delete-confirmation-text="$options.i18n.DELETE_CANDIDATE_CONFIRMATION_MESSAGE"
      :action-primary-text="$options.i18n.DELETE_CANDIDATE_PRIMARY_ACTION_LABEL"
      :modal-title="$options.i18n.DELETE_CANDIDATE_MODAL_TITLE"
    />
  </div>
</template>
