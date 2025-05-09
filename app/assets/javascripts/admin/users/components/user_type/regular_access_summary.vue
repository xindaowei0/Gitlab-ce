<script>
import { GlSprintf, GlLink } from '@gitlab/ui';
import { helpPagePath } from '~/helpers/help_page_helper';
import AccessSummary from './access_summary.vue';

export default {
  components: { AccessSummary, GlSprintf, GlLink },
  methods: { helpPagePath },
};
</script>

<template>
  <access-summary>
    <template #admin>
      <slot></slot>
    </template>
    <template v-if="!$scopedSlots.default" #admin-list>
      <li>{{ s__('AdminUsers|No access.') }}</li>
    </template>

    <template #group-list>
      <li>
        <gl-sprintf
          :message="
            s__(
              'AdminUsers|Based on member role in groups and projects. %{linkStart}Learn more about member roles.%{linkEnd}',
            )
          "
        >
          <template #link="{ content }">
            <gl-link :href="helpPagePath('user/permissions')" target="_blank">
              {{ content }}
            </gl-link>
          </template>
        </gl-sprintf>
      </li>
    </template>

    <template #settings-list>
      <li>
        {{ s__('AdminUsers|Requires at least Maintainer role in specific groups and projects.') }}
      </li>
    </template>
  </access-summary>
</template>
