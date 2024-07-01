import MockAdapter from 'axios-mock-adapter';
import axios from 'axios';
import { nextTick } from 'vue';
import { cloneDeep } from 'lodash';
import { shallowMountExtended } from 'helpers/vue_test_utils_helper';
import RoleDetails from '~/members/components/table/drawer/role_details.vue';
import RoleDetailsDrawer from '~/members/components/table/drawer/role_details_drawer.vue';
import { roleDropdownItems } from '~/members/utils';
import waitForPromises from 'helpers/wait_for_promises';
import { updateableMember } from '../../../mock_data';

describe('CE role details', () => {
  const dropdownItems = roleDropdownItems(updateableMember);
  const currentRole = dropdownItems.flatten[4];
  const newRole = dropdownItems.flatten[2];
  let axiosMock;
  let wrapper;

  const createWrapper = ({ member = cloneDeep(updateableMember) } = {}) => {
    wrapper = shallowMountExtended(RoleDetails, {
      propsData: { member, memberPath: 'user/path/:id' },
      provide: { namespace: 'user' },
    });
  };

  const findDrawer = () => wrapper.findComponent(RoleDetailsDrawer);

  const createWrapperAndSaveRole = ({ statusCode = 200 } = {}) => {
    axiosMock.onPut('user/path/238').replyOnce(statusCode);
    createWrapper();
    findDrawer().vm.$emit('change', newRole);
    findDrawer().vm.$emit('save');
  };

  beforeEach(() => {
    axiosMock = new MockAdapter(axios);
  });

  afterEach(() => {
    axiosMock.restore();
  });

  it('does not show drawer when there is no member', () => {
    createWrapper({ member: null });

    expect(findDrawer().exists()).toBe(false);
  });

  describe('drawer with member', () => {
    beforeEach(createWrapper);

    it('shows drawer with expected props', () => {
      expect(findDrawer().props()).toMatchObject({
        member: updateableMember,
        role: currentRole,
        roles: dropdownItems,
        initialRole: currentRole,
        busy: false,
        alert: null,
      });
    });

    it('emits close event when drawer is closed', () => {
      findDrawer().vm.$emit('close');

      expect(wrapper.emitted('close')).toHaveLength(1);
    });

    it('updates selected role when drawer emits change event', async () => {
      findDrawer().vm.$emit('change', newRole);
      await nextTick();

      expect(findDrawer().props('role')).toBe(newRole);
    });

    it('updates alert when drawer emits update event', async () => {
      const alert = {};
      findDrawer().vm.$emit('update:alert', alert);
      await nextTick();

      expect(findDrawer().props('alert')).toBe(alert);
    });
  });

  describe('when role is saving', () => {
    beforeEach(() => {
      createWrapperAndSaveRole();

      return nextTick();
    });

    it('marks the drawer as busy', () => {
      expect(findDrawer().props('busy')).toBe(true);
    });

    it('emits an update:busy = true event', () => {
      const busyEvents = wrapper.emitted('update:busy');
      expect(busyEvents).toHaveLength(1);
      expect(busyEvents[0][0]).toBe(true);
    });

    it('calls the update role API with expected data', () => {
      expect(axiosMock.history.put[0].data).toBe(
        JSON.stringify({ access_level: 30, member_role_id: null }),
      );
    });
  });

  describe('after role is saved', () => {
    beforeEach(() => {
      createWrapperAndSaveRole();

      return waitForPromises();
    });

    it('changes member role', () => {
      expect(findDrawer().props('role')).toEqual(newRole);
      expect(findDrawer().props('initialRole')).toEqual(newRole);
    });

    it('marks the drawer as not busy', () => {
      expect(findDrawer().props('busy')).toBe(false);
    });

    it('emits an update:busy = false event', () => {
      const busyEvents = wrapper.emitted('update:busy');
      expect(busyEvents).toHaveLength(2);
      expect(busyEvents[1][0]).toBe(false);
    });

    it('shows a success alert', () => {
      expect(findDrawer().props('alert')).toEqual({
        variant: 'success',
        message: 'Role was successfully updated.',
      });
    });
  });

  describe('when there is a role save error', () => {
    beforeEach(() => {
      createWrapperAndSaveRole({ statusCode: 500 });

      return waitForPromises();
    });

    it('shows an error alert', () => {
      expect(findDrawer().props('alert')).toEqual({
        variant: 'danger',
        message: 'Could not update role.',
        dismissible: false,
      });
    });

    it('marks the drawer as not busy', () => {
      expect(findDrawer().props('busy')).toBe(false);
    });
  });

  describe('when the role change is canceled', () => {
    beforeEach(() => {
      createWrapper();
      findDrawer().vm.$emit('update:role', newRole);
      findDrawer().vm.$emit('cancel');
    });

    it('changes the role back to the original role', () => {
      expect(findDrawer().props('role')).toEqual(currentRole);
    });
  });

  describe('alert', () => {
    beforeEach(() => {
      createWrapperAndSaveRole({ statusCode: 500 });

      return waitForPromises();
    });

    it.each(['change', 'cancel', 'close', 'save'])(
      'removes the alert when the drawer emits the %s event',
      async (event) => {
        findDrawer().vm.$emit(event, currentRole);
        await nextTick();

        expect(findDrawer().props('alert')).toBe(null);
      },
    );

    it('removes the alert when the member is changed', async () => {
      await wrapper.setProps({ member: cloneDeep(updateableMember) });

      expect(findDrawer().props('alert')).toBe(null);
    });
  });
});
