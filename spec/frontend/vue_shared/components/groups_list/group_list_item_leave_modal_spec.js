import { shallowMountExtended } from 'helpers/vue_test_utils_helper';
import GroupListItemLeaveModal from '~/vue_shared/components/groups_list/group_list_item_leave_modal.vue';
import DangerConfirmModal from '~/vue_shared/components/confirm_danger/confirm_danger_modal.vue';
import { groups } from 'jest/vue_shared/components/groups_list/mock_data';
import waitForPromises from 'helpers/wait_for_promises';
import { renderLeaveSuccessToast } from '~/vue_shared/components/groups_list/utils';
import { createAlert } from '~/alert';
import { deleteGroupMember } from '~/api/groups_api';

jest.mock('~/vue_shared/components/groups_list/utils', () => ({
  ...jest.requireActual('~/vue_shared/components/groups_list/utils'),
  renderLeaveSuccessToast: jest.fn(),
}));
jest.mock('~/alert');
jest.mock('~/api/groups_api');

describe('GroupListItemLeaveModal', () => {
  let wrapper;

  const userId = 1;
  const [group] = groups;
  const defaultProps = {
    modalId: '123',
    group,
  };

  const createComponent = ({ props = {} } = {}) => {
    window.gon.current_user_id = userId;
    wrapper = shallowMountExtended(GroupListItemLeaveModal, {
      propsData: { ...defaultProps, ...props },
    });
  };

  const findDangerConfirmModal = () => wrapper.findComponent(DangerConfirmModal);
  const fireConfirmEvent = () =>
    findDangerConfirmModal().vm.$emit('confirm', { preventDefault: jest.fn() });

  beforeEach(createComponent);

  it('renders DangerConfirmModal with correct props', () => {
    expect(findDangerConfirmModal().props()).toMatchObject({
      visible: false,
      modalId: defaultProps.modalId,
      phrase: defaultProps.group.fullName,
    });
  });

  it('does render modal', () => {
    expect(findDangerConfirmModal().exists()).toBe(true);
  });

  describe('when leave is confirmed', () => {
    describe('when API call is successful', () => {
      it('calls deleteProject, properly sets loading state, and emits confirm event', async () => {
        deleteGroupMember.mockResolvedValueOnce();

        await fireConfirmEvent();

        expect(deleteGroupMember).toHaveBeenCalledWith(group.id, userId);
        expect(findDangerConfirmModal().props('confirmLoading')).toBe(true);

        await waitForPromises();

        expect(findDangerConfirmModal().props('confirmLoading')).toBe(false);
        expect(wrapper.emitted('confirm')).toEqual([[]]);
        expect(renderLeaveSuccessToast).toHaveBeenCalledWith(group);
        expect(createAlert).not.toHaveBeenCalled();
      });
    });

    describe('when API call is not successful', () => {
      const error = new Error();

      it('calls deleteProject, properly sets loading state, and shows error alert', async () => {
        deleteGroupMember.mockRejectedValue(error);

        await fireConfirmEvent();

        expect(deleteGroupMember).toHaveBeenCalledWith(group.id, userId);
        expect(findDangerConfirmModal().props('confirmLoading')).toBe(true);

        await waitForPromises();

        expect(findDangerConfirmModal().props('confirmLoading')).toBe(false);
        expect(wrapper.emitted('confirm')).toBeUndefined();
        expect(renderLeaveSuccessToast).not.toHaveBeenCalled();
        expect(createAlert).toHaveBeenCalledWith({
          message: 'An error occurred leaving the group. Please refresh the page to try again.',
          error,
          captureError: true,
        });
      });
    });
  });

  describe('when change is emitted', () => {
    beforeEach(() => {
      findDangerConfirmModal().vm.$emit('change', false);
    });

    it('emits `change` event to parent', () => {
      expect(wrapper.emitted('change')).toMatchObject([[false]]);
    });
  });
});
