<script>
import { GlCard, GlLink, GlButton, GlIcon, GlTooltipDirective } from '@gitlab/ui';
import UnarchiveModal from '~/groups_projects/components/unarchive_modal.vue';
import { __, sprintf } from '~/locale';
import { visitUrlWithAlerts } from '~/lib/utils/url_utility';
import { RESOURCE_TYPES } from '~/groups_projects/constants';
import { capitalizeFirstCharacter } from '~/lib/utils/text_utility';

export default {
  name: 'UnarchiveSettings',
  components: {
    GlCard,
    GlLink,
    GlButton,
    GlIcon,
    UnarchiveModal,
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
    ancestorsArchived: {
      type: Boolean,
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
      return sprintf(__('Unarchive %{resourceType}'), { resourceType: this.resourceType });
    },
    bodyText() {
      return sprintf(
        __(
          "Restore your %{resourceType} to an active state. You'll be able to modify its content and settings again.",
        ),
        { resourceType: this.resourceType },
      );
    },
    helpLinkText() {
      return sprintf(__('How do I unarchive a %{resourceType}?'), {
        resourceType: this.resourceType,
      });
    },
    disabledTooltipText() {
      return sprintf(
        __('To unarchive this %{resourceType}, you must unarchive its parent group.'),
        { resourceType: this.resourceType },
      );
    },
  },
  methods: {
    showModal() {
      this.modalVisible = true;
    },
    onModalSuccess() {
      visitUrlWithAlerts(this.resourcePath, [
        {
          id: 'unarchive-success-alert',
          message: sprintf(
            __(
              "%{resourceType} has successfully been restored to an active state. You'll are now able to modify its contents and settings again.",
            ),
            {
              resourceType: capitalizeFirstCharacter(this.resourceType),
            },
          ),
        },
      ]);
    },
  },
};
</script>

<template>
  <gl-card>
    <template #header>
      <h4 class="gl-m-0 gl-flex gl-items-center gl-gap-2 gl-text-base">
        {{ headerText }}
        <gl-icon
          v-gl-tooltip
          name="cancel"
          class="gl-cursor-pointer"
          :title="disabledTooltipText"
          :size="14"
        />
      </h4>
    </template>
    <template #default>
      <p class="gl-mb-0">
        {{ bodyText }}
        <gl-link v-if="helpPath" :href="helpPath" target="_blank">
          {{ helpLinkText }}
        </gl-link>
      </p>
      <template v-if="!ancestorsArchived">
        <gl-button class="gl-mt-5" @click="showModal">
          {{ __('Unarchive') }}
        </gl-button>
        <unarchive-modal
          v-model="modalVisible"
          modal-id="unarchive-settings-modal"
          :resource-type="resourceType"
          :resource-id="resourceId"
          @success="onModalSuccess"
        />
      </template>
    </template>
  </gl-card>
</template>
