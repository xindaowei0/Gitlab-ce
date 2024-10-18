import { GlAlert, GlButton, GlSkeletonLoader } from '@gitlab/ui';
import Vue, { nextTick } from 'vue';
import VueApollo from 'vue-apollo';
import * as Sentry from '~/sentry/sentry_browser_wrapper';
import createMockApollo from 'helpers/mock_apollo_helper';
import waitForPromises from 'helpers/wait_for_promises';
import { shallowMountExtended } from 'helpers/vue_test_utils_helper';
import setWindowLocation from 'helpers/set_window_location_helper';
import { stubComponent } from 'helpers/stub_component';
import { TEST_HOST } from 'spec/test_constants';
import { WORKSPACE_GROUP, WORKSPACE_PROJECT } from '~/issues/constants';
import DeleteModal from '~/packages_and_registries/package_registry/components/delete_modal.vue';
import PackageErrorsCount from '~/packages_and_registries/package_registry/components/list/package_errors_count.vue';
import getPackageErrorsCountQuery from '~/packages_and_registries/package_registry/graphql/queries/get_package_errors_count.query.graphql';
import { errorPackagesListQuery } from '../../mock_data';

Vue.use(VueApollo);

describe('PackageErrorsCount', () => {
  let wrapper;
  let apolloProvider;
  const mockFullPath = 'test-group/test-project';

  const firstPackage = {
    __typename: 'Package',
    id: 'gid://gitlab/Packages::Package/1',
    name: '@gitlab-org/package-15',
    statusMessage: 'custom error message',
    version: '1.0.0',
  };
  const secondPackage = {
    __typename: 'Package',
    id: 'gid://gitlab/Packages::Package/2',
    name: '@gitlab-org/package-16',
    statusMessage: null,
    version: '2.0.0',
  };

  const showMock = jest.fn();
  const defaultProvide = {
    isGroupPage: true,
    fullPath: mockFullPath,
  };

  const mountComponent = ({
    provide = {},
    resolver = jest
      .fn()
      .mockResolvedValue(errorPackagesListQuery({ extend: { count: 1, nodes: [firstPackage] } })),
    stubs = {},
  } = {}) => {
    const requestHandlers = [[getPackageErrorsCountQuery, resolver]];
    apolloProvider = createMockApollo(requestHandlers);

    wrapper = shallowMountExtended(PackageErrorsCount, {
      apolloProvider,
      stubs: {
        DeleteModal: stubComponent(DeleteModal, {
          methods: {
            show: showMock,
          },
        }),
        ...stubs,
      },
      provide: {
        ...defaultProvide,
        ...provide,
      },
    });
  };

  const findErrorPackageAlert = () => wrapper.findComponent(GlAlert);
  const findErrorAlertButton = () => findErrorPackageAlert().findComponent(GlButton);
  const findDeletePackagesModal = () => wrapper.findComponent(DeleteModal);
  const findLoader = () => wrapper.findComponent(GlSkeletonLoader);

  beforeEach(() => {
    jest.spyOn(Sentry, 'captureException').mockImplementation();
  });

  it('renders skeleton loader when loading', () => {
    mountComponent();
    expect(findLoader().exists()).toBe(true);
  });

  describe.each`
    description         | resolverResponse
    ${'empty response'} | ${errorPackagesListQuery({ extend: { nodes: [], count: 0 } })}
    ${'error response'} | ${{ data: { group: null } }}
  `(`with $description`, ({ resolverResponse }) => {
    beforeEach(async () => {
      const resolver = jest.fn().mockResolvedValue(resolverResponse);
      mountComponent({ resolver });

      await waitForPromises();
    });

    it('does not show alert', () => {
      expect(findErrorPackageAlert().exists()).toBe(false);
    });
  });

  describe.each`
    type
    ${WORKSPACE_PROJECT}
    ${WORKSPACE_GROUP}
  `('$type query', ({ type }) => {
    let provide;
    let resolver;

    const isGroupPage = type === WORKSPACE_GROUP;

    beforeEach(() => {
      jest.spyOn(Sentry, 'captureException').mockImplementation();
      provide = { ...defaultProvide, isGroupPage };
      resolver = jest
        .fn()
        .mockResolvedValue(errorPackagesListQuery({ type, extend: { nodes: [], count: 0 } }));

      mountComponent({
        provide,
        resolver,
      });
      return waitForPromises();
    });

    it('calls the resolver with the right parameters', () => {
      expect(resolver).toHaveBeenCalledWith(
        expect.objectContaining({ isGroupPage, fullPath: defaultProvide.fullPath }),
      );
    });

    it('expects not to call sentry', () => {
      expect(Sentry.captureException).not.toHaveBeenCalled();
    });

    describe('when query fails', () => {
      beforeEach(() => {
        resolver = jest.fn().mockRejectedValue(new Error('error'));
        mountComponent({
          provide,
          resolver,
        });
        return waitForPromises();
      });

      it('captures error in Sentry', () => {
        expect(Sentry.captureException).toHaveBeenCalled();
      });

      it('does not show alert', () => {
        expect(findErrorPackageAlert().exists()).toBe(false);
      });
    });
  });

  describe('when an error package is present', () => {
    it('should display an alert with default body message', async () => {
      const withoutStatusMessage = errorPackagesListQuery({
        extend: {
          count: 1,
          nodes: [{ ...secondPackage }],
        },
      });
      mountComponent({
        resolver: jest.fn().mockResolvedValue(withoutStatusMessage),
      });
      await waitForPromises();

      expect(findErrorPackageAlert().exists()).toBe(true);
      expect(findErrorPackageAlert().props('title')).toBe(
        'There was an error publishing @gitlab-org/package-16',
      );
      expect(findErrorPackageAlert().text()).toBe(
        'There was a timeout and the package was not published. Delete this package and try again.',
      );
    });

    it('should display alert body with message set in `statusMessage`', async () => {
      mountComponent();
      await waitForPromises();

      expect(findErrorPackageAlert().exists()).toBe(true);
      expect(findErrorPackageAlert().props('title')).toBe(
        'There was an error publishing @gitlab-org/package-15',
      );
      expect(findErrorPackageAlert().text()).toBe('custom error message');
    });

    describe('`Delete this package` button', () => {
      beforeEach(async () => {
        const withoutStatusMessage = errorPackagesListQuery({
          extend: {
            count: 1,
            nodes: [{ ...secondPackage }],
          },
        });
        mountComponent({
          resolver: jest.fn().mockResolvedValue(withoutStatusMessage),
          stubs: { GlAlert },
        });
        await waitForPromises();
      });

      it('displays the button within the alert', () => {
        expect(findErrorAlertButton().text()).toBe('Delete this package');
      });

      it('has tracking attributes', () => {
        expect(findErrorAlertButton().attributes()).toMatchObject({
          'data-event-tracking': 'click_delete_package_button',
          'data-event-label': 'package_errors_alert',
        });
      });

      it('should display the deletion modal when clicked on the `Delete this package` button', async () => {
        findErrorAlertButton().vm.$emit('click');

        await nextTick();

        expect(showMock).toHaveBeenCalledTimes(1);

        expect(findDeletePackagesModal().props('itemsToBeDeleted')).toStrictEqual([secondPackage]);
      });

      describe('when modal confirms', () => {
        beforeEach(() => {
          findErrorAlertButton().vm.$emit('click');
          findDeletePackagesModal().vm.$emit('confirm');
        });

        it('emits delete when modal confirms', () => {
          expect(wrapper.emitted('confirm-delete')[0][0]).toEqual([secondPackage]);
        });
      });
    });
  });

  describe('when multiple error packages are present', () => {
    const multipleErrorPackages = errorPackagesListQuery({
      extend: {
        count: 2,
        nodes: [firstPackage, secondPackage],
      },
    });

    it('should display an alert with default body message', async () => {
      mountComponent({
        resolver: jest.fn().mockResolvedValue(multipleErrorPackages),
      });
      await waitForPromises();
      expect(findErrorPackageAlert().props('title')).toBe(
        'There were errors publishing 2 packages',
      );
      expect(findErrorPackageAlert().text()).toBe(
        'Failed to publish 2 packages. Delete these packages and try again.',
      );
    });

    describe('`Show packages with errors` link', () => {
      beforeEach(async () => {
        setWindowLocation(`${TEST_HOST}/foo?type=maven&after=1234`);
        mountComponent({
          resolver: jest.fn().mockResolvedValue(multipleErrorPackages),
          stubs: { GlAlert },
        });
        await waitForPromises();
      });

      it('is shown with correct href within the alert', () => {
        expect(findErrorAlertButton().text()).toBe('Show packages with errors');
        expect(findErrorAlertButton().attributes('href')).toBe(`${TEST_HOST}/foo?status=error`);
      });

      it('has tracking attributes', () => {
        expect(findErrorAlertButton().attributes()).toMatchObject({
          'data-event-tracking': 'click_show_packages_with_errors_link',
          'data-event-label': 'package_errors_alert',
        });
      });
    });
  });
});
