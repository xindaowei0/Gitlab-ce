<script>
import { GlTable, GlBadge, GlButton, GlIcon } from '@gitlab/ui';
import { __ } from '~/locale';

export default {
  name: 'ScannerProfileConfiguration',
  components: {
    GlTable,
    GlBadge,
    GlButton,
    GlIcon,
  },
  inject: ['projectFullPath'],
  data() {
    return {
      fields: [
        {
          key: 'scanner',
          label: __('Scanner'),
        },
        {
          key: 'profile',
          label: __('Profile'),
        },
        {
          key: 'status',
          label: __('Status'),
        },
        {
          key: 'lastScan',
          label: __('Last scan'),
        },
        {
          key: 'actions',
          label: '',
        },
      ],
      scanners: [
        {
          id: 'secret-push-protection',
          scannerCode: 'SD',
          scannerName: __('Secret Push Protection'),
          scannerTooltip: __('Prevents secrets from being pushed to your repository'),
          profile: __('No profile applied'),
          statusIcon: 'close',
          statusText: __('Not configured'),
          statusDescription: __('Apply profile to enable'),
          lastScan: '—',
          showApplyButton: true,
        },
      ],
    };
  },
  methods: {
    handleApplyProfile(scanner) {
      this.$emit('apply-profile', scanner);
    },
  },
};
</script>

<template>
  <div>
    <gl-table :items="scanners" :fields="fields" stacked="sm">
      <template #head(profile)="data">
        <div class="gl-display-flex gl-align-items-center">
          <span>{{ data.label }}</span>
          <gl-icon
            v-gl-tooltip
            name="information-o"
            :title="__('Profiles define scanner configurations')"
            class="gl-ml-2"
          />
        </div>
      </template>

      <template #cell(scanner)="{ item }">
        <div class="gl-display-flex gl-align-items-center">
          <div
            class="gl-display-flex gl-align-items-center gl-justify-content-center gl-border gl-mr-3 gl-rounded-base gl-p-2"
            style="width: 32px; height: 32px"
          >
            <span class="gl-font-weight-bold gl-font-sm">{{ item.scannerCode }}</span>
          </div>
          <span class="gl-font-weight-bold">{{ item.scannerName }}</span>
          <gl-icon v-gl-tooltip name="information-o" :title="item.scannerTooltip" class="gl-ml-2" />
        </div>
      </template>

      <template #cell(profile)="{ item }">
        <span>{{ item.profile }}</span>
      </template>

      <template #cell(status)="{ item }">
        <div>
          <div class="gl-display-flex gl-align-items-center gl-mb-2">
            <gl-icon :name="item.statusIcon" class="gl-mr-2 gl-text-red-500" />
            <span>{{ item.statusText }}</span>
          </div>
          <div class="gl-font-sm gl-text-secondary">
            {{ item.statusDescription }}
          </div>
        </div>
      </template>

      <template #cell(lastScan)="{ item }">
        <span>{{ item.lastScan }}</span>
      </template>

      <template #cell(actions)="{ item }">
        <gl-button
          v-if="item.showApplyButton"
          variant="confirm"
          category="secondary"
          size="small"
          icon="eye"
          @click="handleApplyProfile(item)"
        >
          {{ __('Apply default profile') }}
        </gl-button>
      </template>
    </gl-table>
  </div>
</template>
