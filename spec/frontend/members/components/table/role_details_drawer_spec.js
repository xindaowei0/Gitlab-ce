import { GlDrawer, GlBadge, GlSprintf, GlIcon, GlAlert } from '@gitlab/ui';
import MockAdapter from 'axios-mock-adapter';
import axios from 'axios';
import { nextTick } from 'vue';
import { cloneDeep } from 'lodash';
import { shallowMountExtended } from 'helpers/vue_test_utils_helper';
import RoleDetailsDrawer from '~/members/components/table/role_details_drawer.vue';
import MembersTableCell from '~/members/components/table/members_table_cell.vue';
import MemberAvatar from '~/members/components/table/member_avatar.vue';
import { roleDropdownItems } from 'ee/members/utils';
import RoleSelector from '~/members/components/table/role_selector.vue';
import waitForPromises from 'helpers/wait_for_promises';
import GuestOverageConfirmation from 'ee/members/components/table/guest_overage_confirmation.vue';
import { stubComponent } from 'helpers/stub_component';
import { member as baseRoleMember, customRoleMember } from '../../mock_data';

describe('Role details drawer', () => {
  const { permissions } = customRoleMember.customRoles[0];
  const dropdownItems = roleDropdownItems(customRoleMember);
  const customRole1 = dropdownItems.flatten[6];
  const customRole2 = dropdownItems.flatten[7];
  const toastShowMock = jest.fn();
  const confirmOverageMock = jest.fn();
  let axiosMock;
  let wrapper;

  const createWrapper = ({ member, namespace = 'user' } = {}) => {
    wrapper = shallowMountExtended(RoleDetailsDrawer, {
      propsData: { member, memberPath: 'user/path/:id' },
      provide: {
        currentUserId: 1,
        canManageMembers: true,
        namespace,
        group: { path: 'group/path' },
      },
      stubs: {
        GlDrawer,
        MembersTableCell,
        GlSprintf,
        GuestOverageConfirmation: stubComponent(GuestOverageConfirmation, {
          methods: { confirmOverage: confirmOverageMock },
        }),
      },
      mocks: { $toast: { show: toastShowMock } },
    });
  };

  const findDrawer = () => wrapper.findComponent(GlDrawer);
  const findRoleText = () => wrapper.findByTestId('role-text');
  const findRoleSelector = () => wrapper.findComponent(RoleSelector);
  const findCustomRoleBadge = () => wrapper.findComponent(GlBadge);
  const findDescriptionHeader = () => wrapper.findByTestId('description-header');
  const findDescriptionValue = () => wrapper.findByTestId('description-value');
  const findBaseRole = () => wrapper.findByTestId('base-role');
  const findPermissions = () => wrapper.findAllByTestId('permission');
  const findPermissionAt = (index) => findPermissions().at(index);
  const findPermissionNameAt = (index) => wrapper.findAllByTestId('permission-name').at(index);
  const findPermissionDescriptionAt = (index) =>
    wrapper.findAllByTestId('permission-description').at(index);
  const findSaveButton = () => wrapper.findByTestId('save-button');
  const findCancelButton = () => wrapper.findByTestId('cancel-button');
  const findGuestOverageConfirmation = () => wrapper.findComponent(GuestOverageConfirmation);
  const findErrorAlert = () => wrapper.findComponent(GlAlert);

  // Creates wrapper, changes role, then clicks save button.
  const createWrapperWithSaveClick = async (member = cloneDeep(customRoleMember)) => {
    createWrapper({ member });
    findRoleSelector().vm.$emit('input', customRole2);
    await nextTick();
    findSaveButton().vm.$emit('click');

    return nextTick();
  };

  // Creates wrapper, changes role, clicks save button, then emits an event for the guest overage confirmation.
  const createWrapperWithOverageEvent = async ({ member, eventName = 'confirm' } = {}) => {
    await createWrapperWithSaveClick(member);
    findGuestOverageConfirmation().vm.$emit(eventName);

    return waitForPromises();
  };

  beforeEach(() => {
    axiosMock = new MockAdapter(axios);
    axiosMock.onPut('user/path/238').replyOnce(200, { is_using_seat: true });
  });

  afterEach(() => {
    axiosMock.restore();
  });

  it('does not show the drawer when there is no member', () => {
    createWrapper({ member: null });

    expect(findDrawer().exists()).toBe(false);
  });

  describe('when there is a member', () => {
    beforeEach(() => {
      createWrapper({ member: baseRoleMember });
    });

    it('shows the drawer with expected props', () => {
      expect(findDrawer().props()).toMatchObject({ headerSticky: true, open: true, zIndex: 252 });
    });

    it('shows the user avatar', () => {
      expect(wrapper.findComponent(MembersTableCell).props('member')).toBe(baseRoleMember);
      expect(wrapper.findComponent(MemberAvatar).props()).toMatchObject({
        memberType: 'user',
        isCurrentUser: false,
        member: baseRoleMember,
      });
    });

    it('does not show footer buttons', () => {
      expect(findSaveButton().exists()).toBe(false);
      expect(findCancelButton().exists()).toBe(false);
    });

    it('emits close event when drawer is closed', () => {
      findDrawer().vm.$emit('close');

      expect(wrapper.emitted('close')).toHaveLength(1);
    });

    describe('role name', () => {
      it('shows the header', () => {
        expect(wrapper.findByTestId('role-header').text()).toBe('Role');
      });

      it('shows the role name', () => {
        expect(findRoleText().text()).toContain('Owner');
      });
    });

    describe('permissions', () => {
      it('shows the header', () => {
        expect(wrapper.findByTestId('permissions-header').text()).toBe('Permissions');
      });

      it('shows the View permissions button', () => {
        const button = wrapper.findByTestId('view-permissions-button');

        expect(button.text()).toBe('View permissions');
        expect(button.attributes('href')).toBe('/help/user/permissions');
        expect(button.props()).toMatchObject({
          icon: 'external-link',
          variant: 'link',
          target: '_blank',
        });
      });
    });
  });

  describe('when the member has a base role', () => {
    beforeEach(() => {
      createWrapper({ member: baseRoleMember });
    });

    it('does not show the custom role badge', () => {
      expect(findCustomRoleBadge().exists()).toBe(false);
    });

    it('does not show the role description', () => {
      expect(findDescriptionHeader().exists()).toBe(false);
      expect(findDescriptionValue().exists()).toBe(false);
    });

    it('does not show the base role in the permissions section', () => {
      expect(findBaseRole().exists()).toBe(false);
    });

    it('does not show any permissions', () => {
      expect(findPermissions()).toHaveLength(0);
    });
  });

  describe('when the member has a custom role', () => {
    beforeEach(() => {
      createWrapper({ member: customRoleMember });
    });

    it('shows the custom role badge', () => {
      expect(findCustomRoleBadge().props('size')).toBe('sm');
      expect(findCustomRoleBadge().text()).toBe('Custom role');
    });

    it('shows the role description', () => {
      expect(findDescriptionHeader().text()).toBe('Description');
      expect(findDescriptionValue().text()).toBe('Custom role description');
    });

    it('shows the base role in the permissions section', () => {
      expect(findBaseRole().text()).toMatchInterpolatedText('Base role: Owner');
    });

    it('shows the expected number of permissions', () => {
      expect(findPermissions()).toHaveLength(2);
    });

    describe.each(permissions)(`for permission '$name'`, (permission) => {
      const index = permissions.indexOf(permission);

      it('shows the check icon', () => {
        expect(findPermissionAt(index).findComponent(GlIcon).props('name')).toBe('check');
      });

      it('shows the permission name', () => {
        expect(findPermissionNameAt(index).text()).toBe(`Permission ${index}`);
      });

      it('shows the permission description', () => {
        expect(findPermissionDescriptionAt(index).text()).toBe(`Permission description ${index}`);
      });
    });
  });

  describe('role selector', () => {
    it('shows role name when the member cannot be edited', () => {
      createWrapper({ member: baseRoleMember });

      expect(findRoleText().text()).toBe('Owner');
      expect(findRoleSelector().exists()).toBe(false);
    });

    it('shows role selector when member can be edited', () => {
      createWrapper({ member: customRoleMember });

      expect(findRoleText().exists()).toBe(false);
      expect(findRoleSelector().props()).toMatchObject({
        roles: dropdownItems,
        value: customRole1,
        loading: false,
      });
    });
  });

  describe('when role is changed', () => {
    beforeEach(() => {
      createWrapper({ member: customRoleMember });
      findRoleSelector().vm.$emit('input', customRole2);
    });

    it('shows save button', () => {
      expect(findSaveButton().text()).toBe('Update role');
      expect(findSaveButton().props()).toMatchObject({
        variant: 'confirm',
        loading: false,
      });
    });

    it('shows cancel button', () => {
      expect(findCancelButton().props('variant')).toBe('default');
      expect(findCancelButton().props()).toMatchObject({
        variant: 'default',
        loading: false,
      });
    });

    it('shows the new role in the role selector', () => {
      expect(findRoleSelector().props('value')).toBe(customRole2);
    });

    it('changes the shown description', () => {
      expect(findDescriptionValue().text()).toBe('Custom role description 2');
    });

    it('changes the shown permissions', () => {
      expect(findPermissionNameAt(0).text()).toBe('Permission 2');
      expect(findPermissionDescriptionAt(0).text()).toBe('Permission description 2');
      expect(findPermissionNameAt(1).text()).toBe('Permission 3');
      expect(findPermissionDescriptionAt(1).text()).toBe('Permission description 3');
    });

    it('does not call update role API', () => {
      expect(axiosMock.history.put).toHaveLength(0);
    });

    it('does not emit any events', () => {
      expect(Object.keys(wrapper.emitted())).toHaveLength(0);
    });

    it('resets back to initial role when cancel button is clicked', async () => {
      findCancelButton().vm.$emit('click');
      await nextTick();

      expect(findRoleSelector().props('value')).toEqual(customRole1);
    });
  });

  describe('when update role button is clicked', () => {
    beforeEach(() => {
      createWrapperWithSaveClick();
    });

    it('does not call update role API', () => {
      expect(axiosMock.history.put).toHaveLength(0);
    });

    it('disables footer buttons', () => {
      expect(findSaveButton().props('loading')).toBe(true);
      expect(findCancelButton().props('disabled')).toBe(true);
    });

    it('disables role dropdown', () => {
      expect(findRoleSelector().props('loading')).toBe(true);
    });

    it('emits busy event as true', () => {
      const busyEvents = wrapper.emitted('busy');

      expect(busyEvents).toHaveLength(1);
      expect(busyEvents[0][0]).toBe(true);
    });

    it('does not close the drawer when it is trying to close', () => {
      findDrawer().vm.$emit('close');

      expect(wrapper.emitted('close')).toBeUndefined();
    });
  });

  describe('guest confirmation', () => {
    it('calls update role API when guest confirmation is confirmed', async () => {
      await createWrapperWithOverageEvent({ eventName: 'confirm' });
      const expectedData = JSON.stringify({ access_level: 40, member_role_id: 2 });

      expect(axiosMock.history.put[0].data).toBe(expectedData);
    });

    it('resets role when guest confirmation is canceled', async () => {
      await createWrapperWithOverageEvent({ eventName: 'cancel' });

      expect(findRoleSelector().props('value')).toEqual(customRole1);
    });

    it('shows error message if confirmation check failed', async () => {
      await createWrapperWithOverageEvent({ eventName: 'error' });

      expect(findErrorAlert().text()).toBe('Could not check guest overage.');
    });
  });

  describe('when update role API call is finished', () => {
    let member;

    beforeEach(() => {
      member = cloneDeep(customRoleMember);
      return createWrapperWithOverageEvent({ member });
    });

    it('hides footer buttons', () => {
      expect(findSaveButton().exists()).toBe(false);
      expect(findCancelButton().exists()).toBe(false);
    });

    it('enables role selector', () => {
      expect(findRoleSelector().props('loading')).toBe(false);
    });

    it('emits busy event with false', () => {
      const busyEvents = wrapper.emitted('busy');

      expect(busyEvents).toHaveLength(2);
      expect(busyEvents[1][0]).toBe(false);
    });

    it('shows toast', () => {
      expect(toastShowMock).toHaveBeenCalledTimes(1);
      expect(toastShowMock).toHaveBeenCalledWith('Role was successfully updated.');
    });

    it('updates member accessLevel', () => {
      expect(member.accessLevel).toEqual({
        integerValue: 40,
        memberRoleId: 2,
        stringValue: 'Custom role 2',
        description: 'Custom role description 2',
      });
    });

    it('updates member usingLicense', () => {
      expect(member.usingLicense).toBe(true);
    });
  });

  describe('when role admin approval is enabled and role is updated', () => {
    beforeEach(() => {
      axiosMock.reset();
      axiosMock.onPut('user/path/238').replyOnce(200, { enqueued: true });

      return createWrapperWithOverageEvent();
    });

    it('resets role back to initial role', () => {
      expect(findRoleSelector().props('value')).toEqual(customRole1);
    });

    it('shows toast', () => {
      expect(toastShowMock).toHaveBeenCalledTimes(1);
      expect(toastShowMock).toHaveBeenCalledWith(
        'Role change request was sent to the administrator.',
      );
    });
  });

  describe('when update role API fails', () => {
    beforeEach(() => {
      axiosMock.reset();
      axiosMock.onPut('user/path/238').replyOnce(500);

      return createWrapperWithOverageEvent();
    });

    it('enables save and cancel buttons', () => {
      expect(findSaveButton().props('loading')).toBe(false);
      expect(findCancelButton().props('disabled')).toBe(false);
    });

    it('enables role dropdown', () => {
      expect(findRoleSelector().props('loading')).toBe(false);
    });

    it('emits busy event with false', () => {
      const busyEvents = wrapper.emitted('busy');

      expect(busyEvents).toHaveLength(2);
      expect(busyEvents[1][0]).toBe(false);
    });

    it('shows error message', () => {
      expect(findErrorAlert().text()).toBe('Could not update role.');
      expect(findErrorAlert().props('variant')).toBe('danger');
    });
  });
});
