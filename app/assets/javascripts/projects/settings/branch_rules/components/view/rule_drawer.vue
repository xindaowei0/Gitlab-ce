<script>
import { GlDrawer, GlButton, GlFormGroup, GlFormCheckbox } from '@gitlab/ui';
import { DRAWER_Z_INDEX } from '~/lib/utils/constants';
import { getContentWrapperHeight } from '~/lib/utils/dom_utils';
import { convertToGraphQLId, getIdFromGraphQLId } from '~/graphql_shared/utils';
import {
  projectUsersOptions,
  accessLevelsConfig,
  ADMIN_LEVEL,
  MAINTAINERS_LEVEL,
  DEVELOPERS_MAINTAINERS_LEVEL,
} from './constants';

export default {
  DRAWER_Z_INDEX,
  projectUsersOptions,
  accessLevelsConfig,
  ADMIN_LEVEL,
  MAINTAINERS_LEVEL,
  DEVELOPERS_MAINTAINERS_LEVEL,
  components: {
    GlDrawer,
    GlButton,
    GlFormGroup,
    GlFormCheckbox,
    ItemsSelector: () =>
      import('ee_component/projects/settings/branch_rules/components/view/items_selector.vue'),
  },
  props: {
    isOpen: {
      type: Boolean,
      required: true,
    },
    users: {
      type: Array,
      required: false,
      default: () => [],
    },
    groups: {
      type: Array,
      required: false,
      default: () => [],
    },
    roles: {
      type: Array,
      required: true,
    },
    title: {
      type: String,
      required: true,
    },
    groupId: {
      type: Number,
      required: false,
      default: null,
    },
    isLoading: {
      type: Boolean,
      required: true,
    },
  },
  data() {
    return {
      updatedGroups: this.groups,
      updatedUsers: this.users,
      isAdminSelected: this.roles.includes(ADMIN_LEVEL),
      isMaintainersSelected: this.roles.includes(MAINTAINERS_LEVEL),
      isDevelopersAndMaintainersSelected: this.roles.includes(DEVELOPERS_MAINTAINERS_LEVEL),
      isRuleUpdated: false,
    };
  },
  computed: {
    getDrawerHeaderHeight() {
      return getContentWrapperHeight();
    },
  },
  methods: {
    handleRuleDataUpdate(namespace, items) {
      this.isRuleUpdated = true;
      this[namespace] = items;
    },
    formatItemsData(items, keyName, type) {
      return items.map((item) => ({ [keyName]: convertToGraphQLId(type, item.id) }));
    },
    getRuleEditData() {
      const ruleEditData = [
        ...this.formatItemsData(this.updatedUsers, 'userId', 'User'), // eslint-disable-line @gitlab/require-i18n-strings
        ...this.formatItemsData(this.updatedGroups, 'groupId', 'Group'), // eslint-disable-line @gitlab/require-i18n-strings
      ];
      if (this.isAdminSelected) {
        ruleEditData.push({ accessLevel: ADMIN_LEVEL });
      }
      if (this.isMaintainersSelected) {
        ruleEditData.push({ accessLevel: MAINTAINERS_LEVEL });
      }
      if (this.isDevelopersAndMaintainersSelected) {
        ruleEditData.push({ accessLevel: DEVELOPERS_MAINTAINERS_LEVEL });
      }
      return ruleEditData;
    },
    formatItemsIds(items) {
      return items.map((item) => ({ ...item, id: getIdFromGraphQLId(item.id) }));
    },
    editRule() {
      this.$emit('editRule', this.getRuleEditData());
    },
  },
};
</script>

<template>
  <gl-drawer
    :header-height="getDrawerHeaderHeight"
    :z-index="$options.DRAWER_Z_INDEX"
    :open="isOpen"
    @ok="editRule()"
    v-on="$listeners"
  >
    <template #title>
      <h2 class="gl-font-size-h2 gl-mt-0">{{ title }}</h2>
    </template>

    <template #header>
      <gl-button
        variant="confirm"
        :disabled="!isRuleUpdated"
        :loading="isLoading"
        data-testid="save-allowed-to-merge"
        @click="editRule()"
      >
        {{ __('Save changes') }}
      </gl-button>
      <gl-button variant="confirm" category="secondary" @click="$emit('close')">
        {{ __('Cancel') }}
      </gl-button>
    </template>
    <template #default>
      <gl-form-group class="gl-border-none">
        <gl-form-checkbox v-model="isAdminSelected" @change="isRuleUpdated = true">
          {{ $options.accessLevelsConfig[$options.ADMIN_LEVEL].accessLevelLabel }}
        </gl-form-checkbox>
        <gl-form-checkbox v-model="isMaintainersSelected" @change="isRuleUpdated = true">
          {{ $options.accessLevelsConfig[$options.MAINTAINERS_LEVEL].accessLevelLabel }}
        </gl-form-checkbox>
        <gl-form-checkbox
          v-model="isDevelopersAndMaintainersSelected"
          @change="isRuleUpdated = true"
        >
          {{ $options.accessLevelsConfig[$options.DEVELOPERS_MAINTAINERS_LEVEL].accessLevelLabel }}
        </gl-form-checkbox>

        <items-selector
          type="users"
          :items="formatItemsIds(users)"
          is-project-only-namespace
          :users-options="$options.projectUsersOptions"
          data-testid="users-selector"
          @change="handleRuleDataUpdate('updatedUsers', $event)"
        />
        <items-selector
          type="groups"
          :items="formatItemsIds(groups)"
          :group-id="groupId"
          data-testid="groups-selector"
          is-project-only-namespace
          @change="handleRuleDataUpdate('updatedGroups', $event)"
        />
      </gl-form-group>
    </template>
  </gl-drawer>
</template>
