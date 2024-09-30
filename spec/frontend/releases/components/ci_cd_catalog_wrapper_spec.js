import { shallowMount } from '@vue/test-utils';
import CiCdCatalogWrapper from '~/releases/components/ci_cd_catalog_wrapper.vue';

describe('CiCdCatalogWrapper', () => {
  let wrapper;

  const createComponent = ({ scopedSlots } = {}) => {
    wrapper = shallowMount(CiCdCatalogWrapper, {
      provide: {
        projectPath: 'project/path',
      },
      scopedSlots,
    });
  };

  const findButton = () => wrapper.find('button');

  describe('on mount', () => {
    const scopedSlots = {
      default: `
        <button :disabled="props.isCiCdCatalogProject">New release</button>
        `,
    };

    beforeEach(async () => {
      await createComponent({ scopedSlots });
    });

    it('exists', () => {
      expect(findButton().exists()).toBe(true);
    });
  });
});
