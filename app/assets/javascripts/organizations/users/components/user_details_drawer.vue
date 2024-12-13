<script>
import { GlAlert, GlButton, GlCollapsibleListbox, GlDrawer, GlTooltipDirective } from '@gitlab/ui';
import { createAlert } from '~/alert';
import { getContentWrapperHeight } from '~/lib/utils/dom_utils';
import { DRAWER_Z_INDEX } from '~/lib/utils/constants';
import { __, s__ } from '~/locale';
import UserAvatar from '~/vue_shared/components/users_table/user_avatar.vue';
import {
  ACCESS_LEVEL_DEFAULT,
  ACCESS_LEVEL_LABEL,
  ACCESS_LEVEL_OWNER,
} from '~/organizations/shared/constants';
import organizationUserUpdateMutation from '../graphql/mutations/organization_user_update.mutation.graphql';

export default {
  name: 'UserDetailsDrawer',
  components: {
    GlAlert,
    GlButton,
    GlCollapsibleListbox,
    GlDrawer,
    UserAvatar,
  },
  directives: {
    GlTooltip: GlTooltipDirective,
  },
  inject: ['paths'],
  i18n: {
    title: s__('Organization|Organization user details'),
    roleListboxLabel: s__('Organization|Organization role'),
    disabledRoleListboxTooltipText: s__('Organization|Organizations must have at least one owner.'),
    removeSelfAsOwnerWarning: s__(
      'Organization|If you proceed with this change you will lose your owner permissions for this organization, including access to this page.',
    ),
    errorMessage: s__(
      'Organization|An error occurred updating the organization role. Please try again.',
    ),
    successMessage: s__('Organization|Organization role was updated successfully.'),
    save: __('Save'),
    cancel: __('Cancel'),
  },
  roleListboxItems: [
    {
      text: ACCESS_LEVEL_LABEL[ACCESS_LEVEL_DEFAULT],
      value: ACCESS_LEVEL_DEFAULT,
    },
    {
      text: ACCESS_LEVEL_LABEL[ACCESS_LEVEL_OWNER],
      value: ACCESS_LEVEL_OWNER,
    },
  ],
  props: {
    user: {
      type: Object,
      required: false,
      default: null,
    },
  },
  data() {
    const userAccessLevel = this.userAccessLevel(this.user);
    return {
      initialAccessLevel: userAccessLevel,
      selectedAccessLevel: userAccessLevel,
      isSavingInProgress: false,
    };
  },
  computed: {
    isActiveUserCurrentUser() {
      return this.user?.id === window.gon.current_user_id;
    },
    isChangingRole() {
      return this.initialAccessLevel !== this.selectedAccessLevel;
    },
    isSelectedRoleOwner() {
      return this.selectedAccessLevel === ACCESS_LEVEL_OWNER;
    },
    isRoleListboxDisabled() {
      return this.user?.isLastOwner || this.isSavingInProgress;
    },
    roleListboxTooltip() {
      return this.isRoleListboxDisabled ? this.$options.i18n.disabledRoleListboxTooltipText : null;
    },
    showRemoveSelfAsOwnerWarning() {
      return this.isActiveUserCurrentUser && this.isChangingRole && !this.isSelectedRoleOwner;
    },
  },
  watch: {
    user(value) {
      const userAccessLevel = this.userAccessLevel(value);
      this.initialAccessLevel = userAccessLevel;
      this.selectedAccessLevel = userAccessLevel;
    },
  },
  methods: {
    userAccessLevel(user) {
      return user?.accessLevel.stringValue;
    },
    async save() {
      this.setSavingInProgress(true);

      try {
        const {
          data: {
            organizationUserUpdate: { errors },
          },
        } = await this.$apollo.mutate({
          mutation: organizationUserUpdateMutation,
          variables: {
            input: {
              id: this.user.gid,
              accessLevel: this.selectedAccessLevel,
            },
          },
        });

        if (errors.length) {
          createAlert({ message: errors[0] });
          return;
        }

        this.onUpdateSuccess();
      } catch (error) {
        createAlert({ message: this.$options.i18n.errorMessage, error, captureError: true });
      } finally {
        this.setSavingInProgress(false);
      }
    },
    onUpdateSuccess() {
      this.initialAccessLevel = this.selectedAccessLevel;
      this.$toast.show(this.$options.i18n.successMessage);
      this.$emit('role-change');
    },
    setSavingInProgress(value) {
      this.isSavingInProgress = value;
      this.$emit('busy', value);
    },
    close() {
      this.$emit('close');
    },
  },
  getContentWrapperHeight,
  DRAWER_Z_INDEX,
};
</script>

<template>
  <gl-drawer
    v-if="user"
    :header-height="$options.getContentWrapperHeight()"
    header-sticky
    :z-index="$options.DRAWER_Z_INDEX"
    open
    @close="close"
  >
    <template #title>
      <h4 class="gl-m-0">{{ $options.i18n.title }}</h4>
    </template>
    <div>
      <user-avatar :user="user" :admin-user-path="paths.adminUser" />
    </div>
    <div>
      <h5>{{ $options.i18n.roleListboxLabel }}</h5>
      <div
        v-gl-tooltip="{ disabled: !roleListboxTooltip, title: roleListboxTooltip }"
        class="gl-rounded-base focus:gl-focus"
        :tabindex="isRoleListboxDisabled && 0"
      >
        <gl-collapsible-listbox
          v-model="selectedAccessLevel"
          block
          toggle-class="gl-form-input-xl"
          :loading="isSavingInProgress"
          :disabled="isRoleListboxDisabled"
          :items="$options.roleListboxItems"
        />
      </div>
    </div>
    <template #footer>
      <div
        v-if="isChangingRole"
        class="gl-flex gl-flex-col gl-gap-4"
        data-testid="user-details-drawer-footer"
      >
        <gl-alert v-if="showRemoveSelfAsOwnerWarning" variant="warning" :dismissible="false">{{
          $options.i18n.removeSelfAsOwnerWarning
        }}</gl-alert>
        <div class="gl-flex gl-gap-3">
          <gl-button variant="confirm" :disabled="isSavingInProgress" @click="save">{{
            $options.i18n.save
          }}</gl-button>
          <gl-button :disabled="isSavingInProgress" @click="close">{{
            $options.i18n.cancel
          }}</gl-button>
        </div>
      </div>
    </template>
  </gl-drawer>
</template>
