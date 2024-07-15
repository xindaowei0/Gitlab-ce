import { shallowMountExtended } from 'helpers/vue_test_utils_helper';
import VisibilityIcon from '~/vue_shared/components/visibility_icon.vue';
import CiCatalogueBadge from '~/pages/projects/home_panel/components/ci_catalogue_badge.vue';
import ProjectArchivedBadge from '~/pages/projects/home_panel/components/project_archived_badge.vue';
import HomePanelHeading from '~/pages/projects/home_panel/components/home_panel_heading.vue';

describe('HomePanelHeading', () => {
  const defaultProvides = {
    cicdCatalogPath: 'cicd/catalog/path',
    isProjectArchived: true,
    projectName: 'test-project',
    projectVisibilityLevel: 'public',
  }
  let wrapper;

  const createComponent = ( provides = {} ) => {
    wrapper = shallowMountExtended(
      HomePanelHeading,
      {
        provide: {
          ...defaultProvides,
          ...provides,
        },
      }
    );
  };

  const findCiCatalogueBadge = () => wrapper.findComponent(CiCatalogueBadge);
  const findVisibilityIcon = () => wrapper.findComponent(VisibilityIcon);
  const findProjectArchivedBadge = () => wrapper.findComponent(ProjectArchivedBadge);

  it('renders components as expected', () => {
    createComponent();

    expect(findCiCatalogueBadge().exists()).toBe(true);
    expect(findVisibilityIcon().exists()).toBe(true);
    expect(findProjectArchivedBadge().exists()).toBe(true);
    expect(wrapper.text()).toBe(defaultProvides.projectName);
  });

  it('does not render components when not expected', () => {
    createComponent({ cicdCatalogPath: null, isProjectArchived: false });

    expect(findCiCatalogueBadge().exists()).toBe(false);
    expect(findVisibilityIcon().exists()).toBe(true);
    expect(findProjectArchivedBadge().exists()).toBe(false);
    expect(wrapper.text()).toBe(defaultProvides.projectName);
  });
});
