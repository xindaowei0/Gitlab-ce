<script>
import { GlCollapsibleListbox, GlBadge, GlPopover } from '@gitlab/ui';
import { s__ } from '~/locale';
import { visitUrl } from '~/lib/utils/url_utility';
import { ACCESS_LEVEL_PLANNER_STRING } from '~/access_level/constants';

export default {
  components: { GlCollapsibleListbox, GlBadge, GlPopover },
  inject: {
    manageMemberRolesPath: { default: null },
  },
  plannerRole: ACCESS_LEVEL_PLANNER_STRING,
  badgeId: 'planner-role-badge',
  props: {
    roles: {
      type: Array,
      required: true,
    },
    value: {
      type: Object,
      required: false,
      default: null,
    },
    loading: {
      type: Boolean,
      required: false,
      default: false,
    },
    disabled: {
      type: Boolean,
      required: false,
      default: false,
    },
    headerText: {
      type: String,
      required: false,
      default: s__('MemberRole|Change role'),
    },
    placeholder: {
      type: String,
      required: false,
      default: s__('MemberRole|Select a role'),
    },
  },
  computed: {
    manageRolesText() {
      return this.manageMemberRolesPath ? s__('MemberRole|Manage roles') : '';
    },
    toggleText() {
      return this.value ? '' : this.placeholder;
    },
    roleItems() {
      const mapItem = (item) => ({ ...item, value: item.id, text: item.name });

      return this.roles.map((item) => {
        return item.options ? item.options.map(mapItem) : mapItem(item);
      });
    },
  },
  methods: {
    navigateToManageMemberRolesPage() {
      visitUrl(this.manageMemberRolesPath);
    },
    emitRole(selectedValue) {
      const role = this.roleItems.find(({ value }) => value === selectedValue);
      this.$emit('input', role);
    },
  },
};
</script>

<template>
  <gl-collapsible-listbox
    :header-text="headerText"
    :reset-button-label="manageRolesText"
    :items="roleItems"
    :selected="value?.value"
    :toggle-text="toggleText"
    :loading="loading"
    :disabled="disabled"
    block
    @reset="navigateToManageMemberRolesPage"
    @select="emitRole"
  >
    <template #list-item="{ item }">
      <div
        class="gl-line-clamp-2 gl-flex gl-justify-between"
        :class="{ 'gl-font-bold': item.showDescription }"
        data-testid="role-data"
      >
        <span data-testid="role-name">{{ item.text }}</span>
        <template v-if="$options.plannerRole === item.value">
          <gl-badge :id="$options.badgeId" variant="info" class="gl-ml-2">
            {{ __('New') }}
          </gl-badge>
          <gl-popover :target="$options.badgeId">
            {{
              s__(
                'MemberRole|The Planner role is a hybrid of the existing Guest and Reporter roles but designed for users who need access to planning workflows.',
              )
            }}
          </gl-popover>
        </template>
      </div>
      <div
        v-if="item.showDescription"
        class="gl-mt-1 gl-line-clamp-2 gl-text-sm"
        data-testid="role-description"
      >
        <span v-if="item.description" class="gl-text-subtle">{{ item.description }}</span>
        <span v-else class="gl-text-subtle">{{ s__('MemberRole|No description') }}</span>
      </div>
    </template>
  </gl-collapsible-listbox>
</template>
