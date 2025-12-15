<script>
import { GlIcon, GlButton, GlLink, GlSprintf, GlTableLite, GlPopover } from '@gitlab/ui';
import NumberToHumanSize from '~/vue_shared/components/number_to_human_size/number_to_human_size.vue';
import { sprintf, s__ } from '~/locale';
import glFeatureFlagsMixin from '~/vue_shared/mixins/gl_feature_flags_mixin';
import HelpIcon from '~/vue_shared/components/help_icon/help_icon.vue';
import StorageTypeIcon from './storage_type_icon.vue';
import RepositoryHealthDetailsSection from './repository_health_details/repository_health_details_section.vue';

export const STATISTICS_DETAILS_COMPONENTS = {
  repository: RepositoryHealthDetailsSection,
};

export default {
  name: 'ProjectStorageDetail',
  components: {
    GlLink,
    GlIcon,
    GlButton,
    GlTableLite,
    GlSprintf,
    StorageTypeIcon,
    GlPopover,
    NumberToHumanSize,
    HelpIcon,
  },
  mixins: [glFeatureFlagsMixin()],
  props: {
    storageTypes: {
      type: Array,
      required: true,
    },
    project: {
      type: Object,
      required: false,
      default: null,
    },
  },
  computed: {
    storageTypesWithDetails() {
      return this.storageTypes.map((type) => {
        if (this.glFeatures?.projectRepositoriesHealth && STATISTICS_DETAILS_COMPONENTS[type.id]) {
          return {
            ...type,
            detailsComponent: STATISTICS_DETAILS_COMPONENTS[type.id],
            project: this.project,
            _showDetails: false, // GlTableLite uses _showDetails attribute to show #row-details slot
          };
        }

        return type;
      });
    },
  },
  methods: {
    helpLinkAriaLabel(linkTitle) {
      return sprintf(s__('UsageQuota|%{linkTitle} help link'), {
        linkTitle,
      });
    },
    expandDetailsIcon(show) {
      return show ? 'chevron-down' : 'chevron-right';
    },
  },
  projectTableFields: [
    {
      key: 'storageType',
      label: s__('UsageQuota|Storage type'),
      thClass: 'gl-w-9/10',
    },
    {
      key: 'value',
      label: s__('UsageQuota|Usage'),
      thClass: 'gl-w-1/10',
    },
  ],
};
</script>
<template>
  <gl-table-lite :items="storageTypesWithDetails" :fields="$options.projectTableFields">
    <template #cell(storageType)="{ item }">
      <div class="gl-flex gl-flex-row">
        <gl-button
          v-if="item.detailsComponent"
          :data-testid="`${item.id}-show-details-button`"
          :icon="expandDetailsIcon(item._showDetails)"
          category="tertiary"
          @click="item._showDetails = !item._showDetails"
        />
        <storage-type-icon :name="item.id" :data-testid="`${item.id}-icon`" />
        <div class="gl-flex gl-flex-col gl-gap-2">
          <h3
            class="gl-mb-0 gl-mt-2 gl-inline-flex gl-items-center gl-gap-2 gl-text-lg"
            :data-testid="`${item.id}-name`"
          >
            <gl-link
              v-if="item.detailsPath && item.value"
              :data-testid="`${item.id}-details-link`"
              :href="item.detailsPath"
              >{{ item.name }}</gl-link
            >
            <template v-else>
              {{ item.name }}
            </template>
            <gl-link
              v-if="item.helpPath"
              :href="item.helpPath"
              target="_blank"
              class="gl-inline-flex"
              :aria-label="helpLinkAriaLabel(item.name)"
              :data-testid="`${item.id}-help-link`"
            >
              <help-icon />
            </gl-link>
          </h3>
          <p class="gl-mb-0 gl-text-subtle" :data-testid="`${item.id}-description`">
            {{ item.description }}
          </p>
          <p v-if="item.warningMessage" class="gl-mb-0 gl-text-sm">
            <gl-icon name="warning" :size="12" />
            <gl-sprintf :message="item.warningMessage">
              <template #warningLink="{ content }">
                <gl-link :href="item.warningLink" target="_blank" class="gl-text-sm">{{
                  content
                }}</gl-link>
              </template>
            </gl-sprintf>
          </p>
        </div>
      </div>
    </template>

    <template #cell(value)="{ item }">
      <number-to-human-size :value="item.value" :data-testid="item.id + '-value'" />

      <template v-if="item.warning">
        <gl-icon
          :id="item.id + '-warning-icon'"
          name="warning"
          class="gl-mt-2 @lg/panel:gl-ml-2 @lg/panel:gl-mt-0"
          :data-testid="item.id + '-warning-icon'"
        />
        <gl-popover
          triggers="hover focus"
          placement="top"
          :target="item.id + '-warning-icon'"
          :content="item.warning.popoverContent"
          :data-testid="item.id + '-popover'"
        />
      </template>
    </template>

    <template #row-details="{ item }">
      <component
        :is="item.detailsComponent"
        :repository="item"
        :data-testid="`${item.id}-row-details`"
      />
    </template>
  </gl-table-lite>
</template>
