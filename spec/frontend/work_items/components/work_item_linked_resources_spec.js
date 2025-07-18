import { GlIcon, GlLink } from '@gitlab/ui';
import { shallowMountExtended } from 'helpers/vue_test_utils_helper';
import CrudComponent from '~/vue_shared/components/crud_component.vue';
import WorkItemLinkedResources from '~/work_items/components/work_item_linked_resources.vue';

describe('WorkItemLinkedResources component', () => {
  let wrapper;

  const findCrudComponent = () => wrapper.findComponent(CrudComponent);
  const findLinkedResourceItems = () => wrapper.findAllComponents(GlLink);

  const createComponent = ({ linkedResources = [] } = {}) => {
    wrapper = shallowMountExtended(WorkItemLinkedResources, {
      propsData: {
        linkedResources,
      },
    });
  };

  it('does not render CrudComponent when no linked resources are provided', () => {
    createComponent();

    expect(findCrudComponent().exists()).toBe(false);
  });

  describe('when linked resources are provided', () => {
    const mockLinkedResources = [
      { url: 'http://zoom.example.com/j/1234567890?pwd=abcdefghijklmnopqrstuvwxyz' },
    ];

    beforeEach(() => {
      createComponent({ linkedResources: mockLinkedResources });
    });

    it('renders CrudComponent', () => {
      expect(findCrudComponent().props()).toMatchObject({
        anchorId: 'resources',
        count: mockLinkedResources.length,
        isCollapsible: true,
        persistCollapsedState: true,
        title: 'Resources',
      });
    });

    it('renders correct number of linked resource items', () => {
      expect(findLinkedResourceItems()).toHaveLength(mockLinkedResources.length);
    });

    it('renders correct text and link for resource', () => {
      expect(findLinkedResourceItems().at(0).text()).toBe('Zoom link');
      expect(findLinkedResourceItems().at(0).attributes('href')).toBe(mockLinkedResources[0].url);
    });

    it('renders zoom icon for resource', () => {
      expect(findLinkedResourceItems().at(0).findComponent(GlIcon).props('name')).toBe(
        'brand-zoom',
      );
    });
  });
});
