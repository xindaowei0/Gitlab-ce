import Vue, { nextTick } from 'vue';
import VueApollo from 'vue-apollo';
import { GlCollapsibleListbox, GlDrawer } from '@gitlab/ui';
import createMockApollo from 'helpers/mock_apollo_helper';
import organizationUserUpdateMutation from '~/organizations/users/graphql/mutations/organization_user_update.mutation.graphql';
import { mountExtended } from 'helpers/vue_test_utils_helper';
import { pageInfoMultiplePages } from 'jest/organizations/mock_data';
import { createMockDirective, getBinding } from 'helpers/vue_mock_directive';
import UserDetailsDrawer from '~/organizations/users/components/user_details_drawer.vue';
import organizationUserUpdateResponse from 'test_fixtures/graphql/organizations/organization_user_update.mutation.graphql.json';
import UserAvatar from '~/vue_shared/components/users_table/user_avatar.vue';
import waitForPromises from 'helpers/wait_for_promises';
import { createAlert } from '~/alert';
import organizationUserUpdateResponseWithErrors from 'test_fixtures/graphql/organizations/organization_user_update.mutation.graphql_with_errors.json';
import { ACCESS_LEVEL_DEFAULT, ACCESS_LEVEL_OWNER } from '~/organizations/shared/constants';
import { MOCK_PATHS, MOCK_USERS_FORMATTED } from '../mock_data';

Vue.use(VueApollo);

jest.mock('~/alert');

describe('UserDetailsDrawer', () => {
  let wrapper;
  let mockApollo;

  const mockUser = MOCK_USERS_FORMATTED[0];

  const successfulResponseHandler = jest.fn().mockResolvedValue(organizationUserUpdateResponse);
  const mockToastShow = jest.fn();

  const findGlDrawer = () => wrapper.findComponent(GlDrawer);
  const findGlCollapsibleListbox = () => wrapper.findComponent(GlCollapsibleListbox);
  const findUserAvatar = () => wrapper.findComponent(UserAvatar);
  const findFooter = () => wrapper.findByTestId('user-details-drawer-footer');
  const findSaveButton = () => wrapper.findByRole('button', { name: UserDetailsDrawer.i18n.save });
  const findCancelButton = () =>
    wrapper.findByRole('button', { name: UserDetailsDrawer.i18n.cancel });

  const setSelectedRole = (value) => findGlCollapsibleListbox().vm.$emit('select', value);

  const createComponent = ({ propsData = {}, handler = successfulResponseHandler } = {}) => {
    mockApollo = createMockApollo([[organizationUserUpdateMutation, handler]]);

    wrapper = mountExtended(UserDetailsDrawer, {
      propsData: {
        user: mockUser,
        pageInfo: pageInfoMultiplePages,
        ...propsData,
      },
      provide: {
        paths: MOCK_PATHS,
      },
      apolloProvider: mockApollo,
      mocks: {
        $toast: {
          show: mockToastShow,
        },
      },
      directives: {
        GlTooltip: createMockDirective('gl-tooltip'),
      },
    });
  };

  afterEach(() => {
    mockApollo = null;
  });

  describe('when there is no active user', () => {
    beforeEach(() => {
      createComponent({ propsData: { user: null } });
    });

    it('does not render drawer', () => {
      expect(findGlDrawer().exists()).toBe(false);
    });
  });

  describe('when there is an active user', () => {
    beforeEach(() => {
      createComponent();
    });

    it('shows the drawer', () => {
      expect(findGlDrawer().exists()).toBe(true);
      expect(findGlDrawer().props('open')).toBe(true);
    });

    it('shows the drawer title', () => {
      expect(findGlDrawer().text()).toContain(UserDetailsDrawer.i18n.title);
    });

    it('shows the user avatar', () => {
      expect(findUserAvatar().props()).toMatchObject({
        user: mockUser,
        adminUserPath: MOCK_PATHS.adminUser,
      });
    });

    it('does not render tooltip', () => {
      const tooltipContainer = findGlCollapsibleListbox().element.parentNode;
      const tooltip = getBinding(tooltipContainer, 'gl-tooltip');

      expect(tooltip.value.disabled).toBe(true);
      expect(tooltipContainer.getAttribute('tabindex')).toBe(null);
    });

    it('renders role listbox label', () => {
      expect(findGlDrawer().text()).toContain(UserDetailsDrawer.i18n.roleListboxLabel);
    });

    it('renders role listbox correct props', () => {
      expect(findGlCollapsibleListbox().props()).toMatchObject({
        items: UserDetailsDrawer.roleListboxItems,
        selected: mockUser.accessLevel.stringValue,
        disabled: false,
      });
    });

    describe('when user is last owner of organization', () => {
      beforeEach(() => {
        createComponent({
          propsData: {
            loading: false,
            user: { ...mockUser, isLastOwner: true },
          },
        });
      });

      it('renders listbox as disabled', () => {
        expect(findGlCollapsibleListbox().props('disabled')).toBe(true);
      });

      it('renders tooltip and makes element focusable', () => {
        const tooltipContainer = findGlCollapsibleListbox().element.parentNode;
        const tooltip = getBinding(tooltipContainer, 'gl-tooltip');

        expect(tooltip.value).toEqual({
          title: 'Organizations must have at least one owner.',
          disabled: false,
        });
        expect(tooltipContainer.getAttribute('tabindex')).toBe('0');
      });
    });

    describe('when selecting new role', () => {
      describe('when selected role changed', () => {
        beforeEach(() => {
          createComponent({
            propsData: { user: { ...mockUser, accessLevel: ACCESS_LEVEL_OWNER } },
          });

          setSelectedRole(ACCESS_LEVEL_DEFAULT);
        });

        it('shows footer with action buttons', () => {
          expect(findFooter().exists()).toBe(true);
        });

        describe('when save button is clicked', () => {
          it('calls GraphQL mutation with correct variables', async () => {
            await findSaveButton().trigger('click');

            expect(successfulResponseHandler).toHaveBeenCalledWith({
              input: {
                id: mockUser.gid,
                accessLevel: ACCESS_LEVEL_DEFAULT,
              },
            });
          });

          it('shows listbox as loading while waiting for GraphQL mutation', async () => {
            await findSaveButton().trigger('click');
            await nextTick();

            expect(findGlCollapsibleListbox().props('loading')).toBe(true);
          });

          describe('when updating role is successful', () => {
            beforeEach(async () => {
              await findSaveButton().trigger('click');
              await waitForPromises();
            });

            it('shows toast when GraphQL mutation is successful', () => {
              expect(mockToastShow).toHaveBeenCalledWith(
                'Organization role was updated successfully.',
              );
            });

            it('hides footer with action buttons', () => {
              expect(findFooter().exists()).toBe(false);
            });

            it('emits role-change event', () => {
              expect(wrapper.emitted('role-change').length).toBe(1);
            });

            describe('when selected role has been changed again', () => {
              it('shows footer with action buttons', async () => {
                setSelectedRole(ACCESS_LEVEL_OWNER);

                await nextTick();

                expect(findFooter().exists()).toBe(true);
              });
            });
          });
        });

        describe('when cancel button is clicked', () => {
          it('emits close event', async () => {
            await findCancelButton().trigger('click');

            expect(wrapper.emitted('close').length).toBe(1);
          });
        });

        describe('when active user is the current user', () => {
          beforeEach(() => {
            window.gon.current_user_id = mockUser.id;
          });

          describe('when removing self as owner', () => {
            beforeEach(() => {
              createComponent({
                propsData: { user: { ...mockUser, accessLevel: ACCESS_LEVEL_OWNER } },
              });

              setSelectedRole(ACCESS_LEVEL_DEFAULT);
            });

            it('shows warning message', () => {
              expect(findFooter().text()).toContain(
                UserDetailsDrawer.i18n.removeSelfAsOwnerWarning,
              );
            });
          });
        });
      });

      describe('when GraphQL mutation has a validation error', () => {
        beforeEach(() => {
          const errorResponseHandler = jest
            .fn()
            .mockResolvedValue(organizationUserUpdateResponseWithErrors);

          createComponent({
            handler: errorResponseHandler,
            propsData: { user: { ...mockUser, accessLevel: ACCESS_LEVEL_OWNER } },
          });

          setSelectedRole(ACCESS_LEVEL_DEFAULT);
        });

        it('creates an alert', async () => {
          await findSaveButton().trigger('click');
          await waitForPromises();

          expect(createAlert).toHaveBeenCalledWith({
            message: 'You cannot change the access of the last owner from the organization',
          });
        });
      });

      describe('when GraphQL mutation has a network error', () => {
        const error = new Error();

        beforeEach(() => {
          const errorResponseHandler = jest.fn().mockRejectedValue(error);

          createComponent({
            handler: errorResponseHandler,
            propsData: { user: { ...mockUser, accessLevel: ACCESS_LEVEL_OWNER } },
          });

          setSelectedRole(ACCESS_LEVEL_DEFAULT);
        });

        it('creates an alert', async () => {
          await findSaveButton().trigger('click');
          await waitForPromises();

          expect(createAlert).toHaveBeenCalledWith({
            message: 'An error occurred updating the organization role. Please try again.',
            error,
            captureError: true,
          });
        });
      });
    });

    it('does not render footer with action buttons', () => {
      expect(findFooter().exists()).toBe(false);
    });

    describe('when drawer is closed', () => {
      it('emits close event', () => {
        findGlDrawer().vm.$emit('close');

        expect(wrapper.emitted('close').length).toBe(1);
      });
    });
  });
});
