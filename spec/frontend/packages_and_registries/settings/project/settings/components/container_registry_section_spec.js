import { GlLink, GlSprintf } from '@gitlab/ui';
import { shallowMount } from '@vue/test-utils';
import { helpPagePath } from '~/helpers/help_page_helper';
import SettingsSection from '~/vue_shared/components/settings/settings_section.vue';
import ContainerRegistrySection from '~/packages_and_registries/settings/project/components/container_registry_section.vue';
import ContainerExpirationPolicy from '~/packages_and_registries/settings/project/components/container_expiration_policy.vue';
import ContainerProtectionRepositoryRules from '~/packages_and_registries/settings/project/components/container_protection_repository_rules.vue';
import ContainerProtectionTagRules from '~/packages_and_registries/settings/project/components/container_protection_tag_rules.vue';

describe('Container registry project settings section', () => {
  let wrapper;

  const findSettingsSection = () => wrapper.findComponent(SettingsSection);
  const findLink = () => findSettingsSection().findComponent(GlLink);
  const findContainerExpirationPolicy = () => wrapper.findComponent(ContainerExpirationPolicy);
  const findContainerProtectionRepositoryRules = () =>
    wrapper.findComponent(ContainerProtectionRepositoryRules);
  const findContainerProtectionTagRules = () => wrapper.findComponent(ContainerProtectionTagRules);

  const defaultProvide = {
    isContainerRegistryMetadataDatabaseEnabled: true,
  };

  const mountComponent = ({ provide = defaultProvide, props = {} } = {}) => {
    wrapper = shallowMount(ContainerRegistrySection, {
      provide,
      propsData: {
        enabled: false,
        ...props,
      },
      stubs: {
        GlSprintf,
      },
    });
  };

  describe('settings', () => {
    beforeEach(() => {
      mountComponent();
    });

    it('renders with title', () => {
      expect(findSettingsSection().props('heading')).toBe('Container registry');
    });

    it('renders with description', () => {
      expect(findSettingsSection().text()).toBe(
        'The GitLab container registry is a secure and private registry for container images. It’s built on open source software and completely integrated within GitLab. Use GitLab CI/CD to create and publish images. Use the GitLab API to manage the registry across groups and projects.',
      );
    });

    it('renders the help page link with correct href', () => {
      const link = findLink();
      const docsPath = helpPagePath('/user/packages/container_registry/_index.md');

      expect(link.attributes('href')).toBe(docsPath);
    });

    it('renders container registry settings components', () => {
      expect(findContainerExpirationPolicy().exists()).toBe(true);
      expect(findContainerProtectionRepositoryRules().exists()).toBe(true);
      expect(findContainerProtectionTagRules().exists()).toBe(true);
    });
  });

  describe('when "isContainerRegistryMetadataDatabaseEnabled" is set to false', () => {
    it('container protection tag rules settings is hidden', () => {
      mountComponent({
        provide: {
          ...defaultProvide,
          isContainerRegistryMetadataDatabaseEnabled: false,
        },
      });

      expect(findContainerExpirationPolicy().exists()).toBe(true);
      expect(findContainerProtectionRepositoryRules().exists()).toBe(true);
      expect(findContainerProtectionTagRules().exists()).toBe(false);
    });
  });
});
