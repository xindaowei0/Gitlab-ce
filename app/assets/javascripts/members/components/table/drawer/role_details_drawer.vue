<script>
import { GlDrawer, GlButton, GlAlert } from '@gitlab/ui';
import { DRAWER_Z_INDEX } from '~/lib/utils/constants';
import { getContentWrapperHeight } from '~/lib/utils/dom_utils';
import { helpPagePath } from '~/helpers/help_page_helper';
import MembersTableCell from 'ee_else_ce/members/components/table/members_table_cell.vue';
import MemberAvatar from '../member_avatar.vue';
import RoleSelector from './role_selector.vue';

export default {
  components: {
    MemberAvatar,
    MembersTableCell,
    GlDrawer,
    GlButton,
    GlAlert,
    RoleSelector,
  },
  props: {
    member: {
      type: Object,
      required: true,
    },
    role: {
      type: Object,
      required: true,
    },
    roles: {
      type: Object,
      required: true,
    },
    initialRole: {
      type: Object,
      required: true,
    },
    alert: {
      type: Object,
      required: false,
      default: null,
    },
    busy: {
      type: Boolean,
      required: true,
    },
  },
  computed: {
    isRoleChanged() {
      return this.role !== this.initialRole;
    },
  },
  methods: {
    emitClose() {
      // Don't emit the event if the drawer is busy.
      if (!this.busy) {
        this.$emit('close');
      }
    },
  },
  getContentWrapperHeight,
  helpPagePath,
  DRAWER_Z_INDEX,
};
</script>

<template>
  <members-table-cell #default="{ memberType, isCurrentUser, permissions }" :member="member">
    <gl-drawer
      :header-height="$options.getContentWrapperHeight()"
      header-sticky
      :z-index="$options.DRAWER_Z_INDEX"
      open
      @close="emitClose"
    >
      <template #title>
        <h4 class="gl-m-0">{{ s__('MemberRole|Role details') }}</h4>
      </template>

      <!-- Do not remove this div, it's needed because every top-level element in the drawer's body will get padding and
           a bottom border applied to it, and we don't want that to be applied to everything. -->
      <div>
        <h5 class="gl-mr-6">{{ __('Account') }}</h5>

        <member-avatar
          :member-type="memberType"
          :is-current-user="isCurrentUser"
          :member="member"
        />

        <hr />

        <dl>
          <dt class="gl-mb-3" data-testid="role-header">{{ s__('MemberRole|Role') }}</dt>
          <dd class="gl-flex gl-flex-wrap gl-items-baseline gl-gap-3" data-testid="role-content">
            <role-selector
              v-if="permissions.canUpdate"
              :roles="roles"
              :value="role"
              :loading="busy"
              class="gl-w-full"
              @input="$emit('change', $event)"
            />
            <span v-else data-testid="role-text">{{ role.text }}</span>
            <slot name="role-badges"></slot>
          </dd>

          <slot name="description"></slot>

          <dt class="gl-mt-6 gl-mb-3" data-testid="permissions-header">
            {{ s__('MemberRole|Permissions') }}
          </dt>
          <dd class="gl-flex gl-mb-5" data-testid="permissions-content">
            <slot name="base-role"></slot>
            <gl-button
              :href="$options.helpPagePath('user/permissions')"
              icon="external-link"
              variant="link"
              target="_blank"
              data-testid="view-permissions-button"
            >
              {{ s__('MemberRole|View permissions') }}
            </gl-button>
          </dd>

          <slot name="permissions"></slot>
        </dl>
      </div>

      <template #footer>
        <div
          v-if="alert || isRoleChanged"
          class="gl-flex gl-flex-col gl-gap-5"
          data-testid="footer"
        >
          <gl-alert
            v-if="alert"
            :dismissible="alert.dismissible"
            :variant="alert.variant"
            @dismiss="$emit('update:alert', null)"
          >
            {{ alert.message }}
          </gl-alert>

          <div v-if="isRoleChanged">
            <gl-button
              variant="confirm"
              :loading="busy"
              data-testid="save-button"
              @click="$emit('save')"
            >
              {{ s__('MemberRole|Update role') }}
            </gl-button>
            <gl-button
              class="gl-ml-2"
              :disabled="busy"
              data-testid="cancel-button"
              @click="$emit('cancel')"
            >
              {{ __('Cancel') }}
            </gl-button>

            <slot name="footer"></slot>
          </div>
        </div>
      </template>
    </gl-drawer>
  </members-table-cell>
</template>
