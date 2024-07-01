import { GlDrawer, GlAlert } from '@gitlab/ui';
import { shallowMountExtended } from 'helpers/vue_test_utils_helper';
import RoleDetailsDrawer from '~/members/components/table/drawer/role_details_drawer.vue';
import MembersTableCell from '~/members/components/table/members_table_cell.vue';
import MemberAvatar from '~/members/components/table/member_avatar.vue';
import RoleSelector from '~/members/components/table/drawer/role_selector.vue';
import { roleDropdownItems } from '~/members/utils';
import { member as memberData, updateableMember } from '../../../mock_data';

jest.mock('~/lib/utils/dom_utils', () => ({
  ...jest.requireActual('~/lib/utils/dom_utils'),
  getContentWrapperHeight: () => '123',
}));

describe('Role details drawer', () => {
  const dropdownItems = roleDropdownItems(updateableMember);
  const currentRole = dropdownItems.flatten[0];
  const newRole = dropdownItems.flatten[1];
  let wrapper;

  const createWrapper = ({
    member = memberData,
    role = currentRole,
    busy = false,
    initialRole = currentRole,
    alert,
    slots,
  } = {}) => {
    wrapper = shallowMountExtended(RoleDetailsDrawer, {
      propsData: {
        member,
        role,
        busy,
        initialRole,
        alert,
        roles: dropdownItems,
        memberPath: 'user/path/:id',
      },
      provide: {
        currentUserId: 1,
        canManageMembers: true,
      },
      stubs: { GlDrawer, MembersTableCell },
      slots,
    });
  };

  const findDrawer = () => wrapper.findComponent(GlDrawer);
  const findRoleText = () => wrapper.findByTestId('role-text');
  const findRoleSelector = () => wrapper.findComponent(RoleSelector);
  const findSaveButton = () => wrapper.findByTestId('save-button');
  const findCancelButton = () => wrapper.findByTestId('cancel-button');
  const findAlert = () => wrapper.findComponent(GlAlert);

  describe('drawer', () => {
    beforeEach(createWrapper);

    it('shows drawer with expected props', () => {
      expect(findDrawer().props()).toMatchObject({
        headerSticky: true,
        open: true,
        zIndex: 252,
        headerHeight: '123',
      });
    });

    it('shows the drawer title', () => {
      expect(findDrawer().find('h4').text()).toBe('Role details');
    });

    it('emits close event when drawer is closed', () => {
      findDrawer().vm.$emit('close');

      expect(wrapper.emitted('close')).toHaveLength(1);
    });

    it('does not emit close event when drawer is busy', () => {
      createWrapper({ busy: true });
      findDrawer().vm.$emit('close');

      expect(wrapper.emitted('close')).toBeUndefined();
    });
  });

  describe('member avatar', () => {
    beforeEach(createWrapper);

    it('shows the header', () => {
      expect(findDrawer().find('h5').text()).toBe('Account');
    });

    it('shows the avatar with expected props', () => {
      expect(wrapper.findComponent(MembersTableCell).props('member')).toBe(memberData);
      expect(wrapper.findComponent(MemberAvatar).props()).toMatchObject({
        memberType: 'user',
        isCurrentUser: false,
        member: memberData,
      });
    });
  });

  describe('member role', () => {
    it('shows role badges slot content', () => {
      const content = 'badges content';
      createWrapper({ slots: { 'role-badges': content } });

      expect(wrapper.findByTestId('role-content').text()).toContain(content);
    });

    it('shows role text when the member is not editable', () => {
      createWrapper();

      expect(findRoleText().text()).toBe('Guest');
      expect(findRoleSelector().exists()).toBe(false);
    });

    it.each([true, false])(`passes busy state '%s' to role selector`, (busy) => {
      createWrapper({ member: updateableMember, busy });

      expect(findRoleSelector().props('loading')).toBe(busy);
    });

    describe('when member is editable', () => {
      beforeEach(() => createWrapper({ member: updateableMember }));

      it('shows the role selector', () => {
        expect(findRoleText().exists()).toBe(false);
        expect(findRoleSelector().props()).toMatchObject({
          roles: dropdownItems,
          value: currentRole,
        });
      });

      it('emits change event when role is changed', () => {
        findRoleSelector().vm.$emit('input', newRole);

        const updateRoleEvents = wrapper.emitted('change');
        expect(updateRoleEvents).toHaveLength(1);
        expect(updateRoleEvents[0][0]).toBe(newRole);
      });
    });
  });

  describe('description', () => {
    it('shows the description slot content', () => {
      const description = 'description content';
      createWrapper({ slots: { description } });

      expect(wrapper.text()).toContain(description);
    });
  });

  describe('permissions', () => {
    it('shows the header', () => {
      createWrapper();

      expect(wrapper.findByTestId('permissions-header').text()).toBe('Permissions');
    });

    it('shows the View permissions button', () => {
      createWrapper();

      const button = wrapper.findByTestId('view-permissions-button');

      expect(button.text()).toBe('View permissions');
      expect(button.attributes('href')).toBe('/help/user/permissions');
      expect(button.props()).toMatchObject({
        icon: 'external-link',
        variant: 'link',
        target: '_blank',
      });
    });

    it('shows the base role slot content', () => {
      const content = 'base role content';
      createWrapper({ slots: { 'base-role': content } });

      expect(wrapper.findByTestId('permissions-content').text()).toContain(content);
    });

    it('shows the permissions slot content', () => {
      const permissions = 'permissions content';
      createWrapper({ slots: { permissions } });

      expect(wrapper.text()).toContain(permissions);
    });
  });

  describe('footer alert', () => {
    it('does not show alert when there is no alert', () => {
      createWrapper({ alert: null });

      expect(findAlert().exists()).toBe(false);
    });

    describe('when there is an alert', () => {
      it('shows the alert', () => {
        createWrapper({ alert: { message: 'alert', variant: 'info', dismissisble: true } });

        expect(findAlert().props()).toMatchObject({ dismissible: true, variant: 'info' });
        expect(findAlert().text()).toBe('alert');
      });

      it('emits update:alert event when alert is dismissed', () => {
        createWrapper({ alert: {} });
        findAlert().vm.$emit('dismiss');

        expect(wrapper.emitted('update:alert')).toHaveLength(1);
      });
    });
  });

  describe('footer buttons', () => {
    it('does not show buttons when role is not changed', () => {
      createWrapper({ isRoleChanged: false });

      expect(findSaveButton().exists()).toBe(false);
      expect(findCancelButton().exists()).toBe(false);
    });

    it.each([true, false])(`passes busy state '%s' to footer buttons`, (busy) => {
      createWrapper({ role: newRole, busy });

      expect(findSaveButton().props('loading')).toBe(busy);
      expect(findCancelButton().props('disabled')).toBe(busy);
    });

    describe('when role is changed', () => {
      beforeEach(() => createWrapper({ role: newRole }));

      it('shows footer buttons', () => {
        expect(findSaveButton().props('variant')).toBe('confirm');
        expect(findSaveButton().text()).toBe('Update role');
        expect(findCancelButton().props('variant')).toBe('default');
        expect(findCancelButton().text()).toBe('Cancel');
      });

      it('emits save event when save button is clicked', () => {
        findSaveButton().vm.$emit('click');

        expect(wrapper.emitted('save')).toHaveLength(1);
      });

      it('emits cancel event when cancel button is clicked', () => {
        findCancelButton().vm.$emit('click');

        expect(wrapper.emitted('cancel')).toHaveLength(1);
      });
    });
  });

  describe('footer slot content', () => {
    const slots = { footer: 'content' };

    it('does not show content when role is not changed', () => {
      createWrapper({ slots });

      expect(wrapper.findByTestId('footer').exists()).toBe(false);
    });

    it('shows footer slot content when role is changed', () => {
      createWrapper({ role: newRole, slots });

      expect(wrapper.findByTestId('footer').text()).toContain('content');
    });
  });
});
