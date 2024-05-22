import { GlToggle, GlIcon, GlSprintf, GlLink } from '@gitlab/ui';
import { shallowMountExtended } from 'helpers/vue_test_utils_helper';
import ProtectionToggle from '~/projects/settings/branch_rules/components/view/protection_toggle.vue';

describe('ProtectionToggle', () => {
  let wrapper;

  const createComponent = ({
    props = {},
    provided = {},
    glFeatures = { editBranchRules: true },
  } = {}) => {
    wrapper = shallowMountExtended(ProtectionToggle, {
      stubs: {
        GlToggle,
        GlIcon,
        GlLink,
        GlSprintf,
      },
      provide: {
        canEdit: true,
        glFeatures,
        ...provided,
      },
      propsData: {
        dataTestId: 'force-push',
        label: 'Force Push',
        isProtected: false,
        ...props,
      },
    });
  };

  const findProtectionToggle = () => wrapper.findComponent(GlToggle);
  const findProtectionIcon = () => wrapper.findByTestId('force-push-icon');

  describe('when user can edit', () => {
    beforeEach(() => {
      createComponent();
    });

    it('renders the toggle', () => {
      expect(findProtectionToggle().exists()).toBe(true);
    });

    it('does not render the protection icon', () => {
      expect(findProtectionIcon().exists()).toBe(false);
    });
  });

  describe('when user cannot edit', () => {
    beforeEach(() => {
      createComponent({ provided: { canEdit: false } });
    });

    it('does not render the toggle', () => {
      expect(findProtectionToggle().exists()).toBe(false);
    });

    it('renders the protection icon', () => {
      expect(findProtectionIcon().exists()).toBe(true);
    });

    it('renders label if iconTitle is not provided', () => {
      expect(wrapper.text()).toContain('Force Push');
    });

    it('renders iconTitle if provided', () => {
      createComponent({ props: { iconTitle: 'icon title' }, provided: { canEdit: false } });

      expect(wrapper.text()).toContain('icon title');
    });

    it('renders the correct icon when the protection is off', () => {
      expect(findProtectionIcon().props('name')).toBe('status-failed');
      expect(findProtectionIcon().attributes('class')).toContain('gl-text-red-500');
    });

    it('renders the correct icon when the protection is on', () => {
      createComponent({ props: { isProtected: true }, provided: { canEdit: false } });

      expect(findProtectionIcon().props('name')).toBe('check-circle-filled');
      expect(findProtectionIcon().attributes('class')).toContain('gl-fill-green-500');
    });
  });

  describe('when glFeatures.editBranchRules is false', () => {
    beforeEach(() => {
      createComponent({ glFeatures: { editBranchRules: false } });
    });

    it('does not render the toggle even for users with edit privileges', () => {
      expect(findProtectionToggle().exists()).toBe(false);
    });
  });
});
