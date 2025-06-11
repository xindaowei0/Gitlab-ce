import { GlCard, GlIcon, GlLink, GlButton, GlAlert } from '@gitlab/ui';
import { shallowMountExtended } from 'helpers/vue_test_utils_helper';
import PipelineSecretDetectionFeatureCard from '~/security_configuration/components/pipeline_secret_detection_feature_card.vue';
import ManageViaMr from '~/vue_shared/security_configuration/components/manage_via_mr.vue';

describe('PipelineSecretDetectionFeatureCard component', () => {
  let feature;
  let wrapper;

  const createComponent = (propsData = {}, provide = {}) => {
    wrapper = shallowMountExtended(PipelineSecretDetectionFeatureCard, {
      propsData: {
        feature,
        ...propsData,
      },
      provide: {
        projectFullPath: 'group/project',
        userIsProjectAdmin: true,
        ...provide,
      },
      stubs: {
        ManageViaMr: true,
        GlCard,
      },
    });
  };

  const makeFeature = (overrides = {}) => ({
    type: 'secret_detection',
    name: 'Secret Detection',
    description: 'Analyze your source code for known secrets.',
    helpPath: '/help/user/application_security/secret_detection',
    configurationHelpPath: '/help/user/application_security/secret_detection/configuration',
    available: true,
    configured: false,
    ...overrides,
  });

  const findCard = () => wrapper.findComponent(GlCard);
  const findFeatureName = () => wrapper.find('h3');
  const findDescription = () => wrapper.find('p');
  const findLearnMoreLink = () => wrapper.findComponent(GlLink);
  const findFeatureStatus = () => wrapper.findByTestId('feature-status');
  const findManageViaMr = () => wrapper.findComponent(ManageViaMr);
  const findSuccessIcon = () => wrapper.findComponent(GlIcon);
  const findAlert = () => wrapper.findComponent(GlAlert);

  const findLinks = ({ text, href }) =>
    wrapper
      .findAllComponents(GlButton)
      .filter((button) => button.text() === text && button.attributes('href') === href);

  const findConfigGuideLinks = () =>
    findLinks({ text: 'Configuration guide', href: feature.configurationHelpPath });

  afterEach(() => {
    feature = undefined;
  });

  describe('basic structure', () => {
    beforeEach(() => {
      feature = makeFeature();
      createComponent();
    });

    it('renders the card component', () => {
      expect(findCard().exists()).toBe(true);
    });

    it('shows the name', () => {
      expect(findFeatureName().text()).toContain(feature.name);
    });

    it('shows the description', () => {
      expect(findDescription().text()).toContain(feature.description);
    });

    it('shows the help link', () => {
      const learnMoreLink = findLearnMoreLink();
      expect(learnMoreLink.exists()).toBe(true);
      expect(learnMoreLink.attributes('href')).toBe(feature.helpPath);
      expect(learnMoreLink.attributes('target')).toBe('_blank');
      expect(learnMoreLink.text()).toBe('Learn more.');
    });

    it('should catch and emit manage-via-mr error', () => {
      const manageViaMr = findManageViaMr();
      const errorMessage = 'Test error message';

      manageViaMr.vm.$emit('error', errorMessage);

      expect(wrapper.emitted('error')).toEqual([[errorMessage]]);
    });
  });

  describe('status', () => {
    describe.each`
      context                      | available | configured | expectedStatus
      ${'a configured feature'}    | ${true}   | ${true}    | ${'Enabled'}
      ${'an unconfigured feature'} | ${true}   | ${false}   | ${'Not enabled'}
      ${'an unavailable feature'}  | ${false}  | ${false}   | ${''}
    `('given $context', ({ available, configured, expectedStatus }) => {
      beforeEach(() => {
        feature = makeFeature({ available, configured });
        createComponent();
      });

      it(`shows the status "${expectedStatus}"`, () => {
        expect(findFeatureStatus().text().trim()).toBe(expectedStatus);
      });

      if (configured) {
        it('shows a success icon', () => {
          expect(findSuccessIcon().props('name')).toBe('check-circle-filled');
        });
      }
    });
  });

  describe('actions', () => {
    describe.each`
      context                                    | available | configured | configurationHelpPath | canRender | expectedAction
      ${'unavailable'}                           | ${false}  | ${false}   | ${'/help'}            | ${false}  | ${null}
      ${'available, ManageViaMr can render'}     | ${true}   | ${false}   | ${'/help'}            | ${true}   | ${'manage-via-mr'}
      ${'available, ManageViaMr cannot render'}  | ${true}   | ${false}   | ${'/help'}            | ${false}  | ${'config-guide'}
      ${'available, no configurationHelpPath'}   | ${true}   | ${false}   | ${null}               | ${false}  | ${null}
      ${'configured, ManageViaMr can render'}    | ${true}   | ${true}    | ${'/help'}            | ${true}   | ${null}
      ${'configured, ManageViaMr cannot render'} | ${true}   | ${true}    | ${'/help'}            | ${false}  | ${'config-guide'}
    `(
      'given $context feature',
      ({ available, configured, configurationHelpPath, canRender, expectedAction }) => {
        beforeEach(() => {
          feature = makeFeature({ available, configured, configurationHelpPath });
          jest.spyOn(ManageViaMr, 'canRender').mockReturnValue(canRender);
          createComponent();
        });

        it(`shows ${expectedAction || 'no'} action`, () => {
          const expectManageViaMr = expectedAction === 'manage-via-mr';
          const expectConfigGuide = expectedAction === 'config-guide';

          expect(findManageViaMr().exists()).toBe(expectManageViaMr);

          if (expectManageViaMr) {
            expect(findManageViaMr().props('feature')).toBe(feature);
            expect(findManageViaMr().props('variant')).toBe('confirm');
            expect(findManageViaMr().props('category')).toBe('primary');
          }

          const configGuideLinks = findConfigGuideLinks();
          if (expectConfigGuide) {
            expect(configGuideLinks).toHaveLength(1);
            expect(configGuideLinks.at(0).props('icon')).toBe('external-link');
          } else {
            expect(configGuideLinks).toHaveLength(0);
          }
        });
      },
    );
  });

  describe('error handling', () => {
    beforeEach(() => {
      feature = makeFeature();
      createComponent();
    });

    it('does not show alert initially', () => {
      expect(findAlert().exists()).toBe(false);
    });

    it('shows alert when error occurs', async () => {
      const errorMessage = 'Something went wrong';
      await wrapper.vm.onError(errorMessage);

      expect(findAlert().exists()).toBe(true);
      expect(findAlert().text()).toBe(errorMessage);
      expect(findAlert().props('variant')).toBe('danger');
    });

    it('can dismiss alert', async () => {
      await wrapper.vm.onError('Test error');
      expect(findAlert().exists()).toBe(true);

      await findAlert().vm.$emit('dismiss');
      expect(findAlert().exists()).toBe(false);
    });
  });

  describe('computed properties', () => {
    it('computes available correctly', () => {
      feature = makeFeature({ available: true });
      createComponent();
      expect(wrapper.vm.available).toBe(true);

      feature = makeFeature({ available: false });
      createComponent();
      expect(wrapper.vm.available).toBe(false);
    });

    it('computes enabled correctly', () => {
      feature = makeFeature({ available: true, configured: true });
      createComponent();
      expect(wrapper.vm.enabled).toBe(true);

      feature = makeFeature({ available: true, configured: false });
      createComponent();
      expect(wrapper.vm.enabled).toBe(false);

      feature = makeFeature({ available: false, configured: true });
      createComponent();
      expect(wrapper.vm.enabled).toBe(false);
    });

    it('computes showManageViaMr correctly', () => {
      feature = makeFeature();
      jest.spyOn(ManageViaMr, 'canRender').mockReturnValue(true);
      createComponent();
      expect(wrapper.vm.showManageViaMr).toBe(true);

      jest.spyOn(ManageViaMr, 'canRender').mockReturnValue(false);
      createComponent();
      expect(wrapper.vm.showManageViaMr).toBe(false);
    });
  });
});
