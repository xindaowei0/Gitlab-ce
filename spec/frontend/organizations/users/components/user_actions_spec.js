import { MOCK_USERS_FORMATTED } from 'jest/organizations/users/mock_data';
import UserActions from '~/organizations/users/components/user_actions.vue';
import ListActions from '~/vue_shared/components/list_actions/list_actions.vue';
import { shallowMountExtended, mountExtended } from 'helpers/vue_test_utils_helper';
import { ACTION_DELETE, ACTION_DELETE_WITH_CONTRIBUTIONS } from '~/organizations/users/constants';
import eventHub, {
  EVENT_OPEN_DELETE_USER_MODAL,
} from '~/admin/users/components/modals/delete_user_modal_event_hub';

describe('UserActions', () => {
  let wrapper;

  const user = MOCK_USERS_FORMATTED[0];

  const findListActions = () => wrapper.findComponent(ListActions);
  const findDeleteUserButton = () =>
    wrapper.findByRole('button', { name: UserActions.i18n.delete.primaryButtonLabel });
  const findDeleteUserWithContributionButton = () =>
    wrapper.findByRole('button', {
      name: UserActions.i18n.deleteWithContributions.primaryButtonLabel,
    });

  const createComponent = ({
    mountFn = shallowMountExtended,
    props = {},
    userPermissions = user.userPermissions,
  }) => {
    wrapper = mountFn(UserActions, {
      propsData: {
        user: { ...user, userPermissions },
        ...props,
      },
    });
  };

  describe('when user has deleteUser permission', () => {
    it('renders list actions with correct props', () => {
      createComponent({ userPermissions: { deleteUser: true } });

      expect(findListActions().exists()).toBe(true);
      expect(findListActions().props('availableActions')).toMatchObject([
        ACTION_DELETE,
        ACTION_DELETE_WITH_CONTRIBUTIONS,
      ]);
    });

    describe('when action buttons are triggered', () => {
      beforeEach(() => {
        createComponent({ mountFn: mountExtended, userPermissions: { deleteUser: true } });

        jest.spyOn(eventHub, '$emit').mockImplementation();
      });

      describe('when delete user button is clicked', () => {
        it('emits an event to open the delete user modal', () => {
          findDeleteUserButton().trigger('click');

          expect(eventHub.$emit).toHaveBeenCalledWith(
            EVENT_OPEN_DELETE_USER_MODAL,
            expect.objectContaining({
              username: user.username,
              userDeletionObstacles: [],
              i18n: UserActions.i18n.delete,
            }),
          );
        });
      });

      describe('when delete user with contributions button is clicked', () => {
        it('emits an event to open the delete user modal', () => {
          findDeleteUserWithContributionButton().trigger('click');

          expect(eventHub.$emit).toHaveBeenCalledWith(
            EVENT_OPEN_DELETE_USER_MODAL,
            expect.objectContaining({
              username: user.username,
              userDeletionObstacles: [],
              i18n: UserActions.i18n.deleteWithContributions,
            }),
          );
        });
      });
    });
  });

  describe('when user has no deleteUser permission', () => {
    beforeEach(() => {
      createComponent({ userPermissions: { deleteUser: false } });
    });

    it('does not render list actions', () => {
      expect(findListActions().exists()).toBe(false);
    });
  });
});
