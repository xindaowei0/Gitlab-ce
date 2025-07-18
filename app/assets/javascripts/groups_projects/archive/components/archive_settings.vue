<script>
import { GlCard, GlLink, GlButton, GlTooltipDirective } from '@gitlab/ui';
import ArchiveModal from '~/groups_projects/components/archive_modal.vue';
import { __, sprintf } from '~/locale';
import { visitUrl } from '~/lib/utils/url_utility';
import { RESOURCE_TYPES } from '~/groups_projects/constants';

export default {
  name: 'ArchiveSettings',
  components: {
    GlCard,
    GlLink,
    GlButton,
    ArchiveModal,
  },
  directives: {
    GlTooltip: GlTooltipDirective,
  },
  props: {
    resourceType: {
      type: String,
      required: true,
      validator: (value) => RESOURCE_TYPES.includes(value),
    },
    resourceId: {
      type: String,
      required: true,
    },
    resourcePath: {
      type: String,
      required: true,
    },
    helpPath: {
      type: String,
      required: false,
      default: null,
    },
  },
  data() {
    return {
      modalVisible: false,
    };
  },
  computed: {
    headerText() {
      return sprintf(__('Archive %{resourceType}'), { resourceType: this.resourceType });
    },
    bodyText() {
      return sprintf(
        __(
          'Make your %{resourceType} read-only while preserving all data and access to its repository, issues, and merge requests.',
        ),
        { resourceType: this.resourceType },
      );
    },
    helpLinkText() {
      return sprintf(__('How do I archive a %{resourceType}?'), {
        resourceType: this.resourceType,
      });
    },
  },
  methods: {
    showModal() {
      this.modalVisible = true;
    },
    onModalSuccess() {
      visitUrl(this.resourcePath);
    },
  },
};
</script>

<template>
  <gl-card>
    <template #header>
      <h4 class="gl-m-0 gl-text-base">{{ headerText }}</h4>
    </template>
    <template #default>
      <p>
        {{ bodyText }}
        <gl-link v-if="helpPath" :href="helpPath" target="_blank">
          {{ helpLinkText }}
        </gl-link>
      </p>
      <gl-button @click="showModal">
        {{ __('Archive') }}
      </gl-button>
      <archive-modal
        v-model="modalVisible"
        modal-id="archive-settings-modal"
        :resource-type="resourceType"
        :resource-id="resourceId"
        @success="onModalSuccess"
      />
    </template>
  </gl-card>
</template>
