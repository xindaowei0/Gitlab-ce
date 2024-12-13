import { GlButton, GlKeysetPagination, GlLoadingIcon } from '@gitlab/ui';
import { mountExtended } from 'helpers/vue_test_utils_helper';
import UsersView from '~/organizations/users/components/users_view.vue';
import UserDetailsDrawer from '~/organizations/users/components/user_details_drawer.vue';
import UsersTable from '~/vue_shared/components/users_table/users_table.vue';
import { pageInfoMultiplePages } from 'jest/organizations/mock_data';
import { ACCESS_LEVEL_LABEL } from '~/organizations/shared/constants';
import { MOCK_PATHS, MOCK_USERS_FORMATTED } from '../mock_data';

describe('UsersView', () => {
  let wrapper;

  const createComponent = ({ propsData = {} } = {}) => {
    wrapper = mountExtended(UsersView, {
      propsData: {
        loading: false,
        users: MOCK_USERS_FORMATTED,
        pageInfo: pageInfoMultiplePages,
        ...propsData,
      },
      provide: {
        paths: MOCK_PATHS,
      },
    });
  };

  const findGlLoading = () => wrapper.findComponent(GlLoadingIcon);
  const findUsersTable = () => wrapper.findComponent(UsersTable);
  const findGlKeysetPagination = () => wrapper.findComponent(GlKeysetPagination);
  const findGlButton = () => wrapper.findComponent(GlButton);
  const findUserDetailsDrawer = () => wrapper.findComponent(UserDetailsDrawer);

  describe.each`
    description                            | loading  | usersData
    ${'when loading'}                      | ${true}  | ${[]}
    ${'when not loading and has users'}    | ${false} | ${MOCK_USERS_FORMATTED}
    ${'when not loading and has no users'} | ${false} | ${[]}
  `('$description', ({ loading, usersData }) => {
    beforeEach(() => {
      createComponent({ propsData: { loading, users: usersData } });
    });

    it(`does ${loading ? '' : 'not '}render loading icon`, () => {
      expect(findGlLoading().exists()).toBe(loading);
    });

    it(`does ${!loading ? '' : 'not '}render users table`, () => {
      expect(findUsersTable().exists()).toBe(!loading);
    });

    it(`does ${!loading ? '' : 'not '}render pagination`, () => {
      expect(findGlKeysetPagination().exists()).toBe(Boolean(!loading));
    });
  });

  describe('Pagination', () => {
    beforeEach(() => {
      createComponent();
    });

    it('@next event forwards up to the parent component', () => {
      findGlKeysetPagination().vm.$emit('next');

      expect(wrapper.emitted('next')).toHaveLength(1);
    });

    it('@prev event forwards up to the parent component', () => {
      findGlKeysetPagination().vm.$emit('prev');

      expect(wrapper.emitted('prev')).toHaveLength(1);
    });
  });

  describe('Organization role component', () => {
    beforeEach(() => {
      createComponent();
    });

    it('should render an organization role button with correct text', () => {
      const userAccessLevel = MOCK_USERS_FORMATTED[0].accessLevel.stringValue.toLowerCase();

      expect(findGlButton().text()).toBe(ACCESS_LEVEL_LABEL[userAccessLevel]);
    });

    describe('when the organization role button is clicked', () => {
      beforeEach(async () => {
        await findGlButton().trigger('click');
      });

      it('should set the active user in the user details drawer as the selected user', () => {
        expect(findUserDetailsDrawer().props('user')).toBe(MOCK_USERS_FORMATTED[0]);
      });

      describe('when the user details drawer is closed', () => {
        it('should reset the active user in the user details drawer to null', async () => {
          await findUserDetailsDrawer().vm.$emit('close');

          expect(findGlButton().props('user')).toBeUndefined();
        });
      });
    });

    describe('when the user details drawer is in a busy state', () => {
      it('should disable the organization role button', async () => {
        await findUserDetailsDrawer().vm.$emit('busy', true);

        expect(findGlButton().props('disabled')).toBe(true);
      });
    });

    describe('when the user role has been changed', () => {
      it('emits role-change event', async () => {
        await findUserDetailsDrawer().vm.$emit('role-change');

        expect(wrapper.emitted('role-change').length).toBe(1);
      });
    });
  });
});
