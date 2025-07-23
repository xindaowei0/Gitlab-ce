import { GlButton, GlCard, GlLink } from '@gitlab/ui';
import { shallowMount } from '@vue/test-utils';
import ArchiveSettings from '~/groups_projects/archive/components/archive_settings.vue';
import { RESOURCE_TYPES } from '~/groups_projects/constants';

jest.mock('~/lib/utils/url_utility');

describe('ArchiveSettings', () => {
  let wrapper;

  const defaultProps = {
    resourceType: RESOURCE_TYPES.GROUP,
    resourcePath: '/groups/test-group',
    resourceId: '123',
    helpPath: '/help-path',
  };

  const createComponent = ({ props = {} } = {}) => {
    wrapper = shallowMount(ArchiveSettings, {
      propsData: { ...defaultProps, ...props },
    });
  };

  const findGlCard = () => wrapper.findComponent(GlCard);
  const findGlButton = () => wrapper.findComponent(GlButton);
  const findGlLink = () => wrapper.findComponent(GlLink);

  describe.each(Object.values(RESOURCE_TYPES))('for %s', (resourceType) => {
    it('renders card header', () => {
      createComponent({ props: { resourceType } });

      expect(findGlCard().text()).toContain(`Archive ${resourceType}`);
    });

    it('renders card body', () => {
      createComponent({ props: { resourceType } });

      expect(findGlCard().text()).toContain(
        `Make your ${resourceType} read-only while preserving all data and access to its repository, issues, and merge requests.`,
      );
    });

    describe('when helpPath is provided', () => {
      it('renders helpLink', () => {
        createComponent({ props: { resourceType } });

        expect(findGlLink().text()).toBe(`How do I archive a ${resourceType}?`);
      });
    });

    describe('when helpPath is not provided', () => {
      it('does not render helpLink', () => {
        createComponent({ props: { resourceType, helpPath: null } });

        expect(findGlLink().exists()).toBe(false);
      });
    });

    it('renders archive button', () => {
      createComponent({ props: { resourceType } });

      expect(findGlButton().text()).toBe('Archive');
    });
  });
});
