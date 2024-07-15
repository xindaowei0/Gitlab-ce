import { GlBadge } from '@gitlab/ui';
import { shallowMountExtended } from 'helpers/vue_test_utils_helper';
import CiCatalogueBadge from '~/pages/projects/home_panel/components/ci_catalogue_badge.vue';

describe('CiCatalogueBadge', () => {
  const cicdCatalogPath = 'cicd/catalog/path';
  let wrapper;

  const createComponent = () => {
    wrapper = shallowMountExtended(
      CiCatalogueBadge,
      {
        propsData: {
          cicdCatalogPath,
        },
      }
    );
  };

  const findGlBadge = () => wrapper.findComponent(GlBadge);

  it('renders component as expected', () => {
    createComponent();

    expect(findGlBadge().exists()).toBe(true);
    expect(findGlBadge().attributes('href')).toBe(cicdCatalogPath);
  });
});
