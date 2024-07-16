import { GlLoadingIcon } from '@gitlab/ui';
import { shallowMount } from '@vue/test-utils';
import InfoSection from '~/performance_bar/components/info_modal/info_section.vue';

let wrapper;
const defaultProps = { isLoading: false, items: [], title: 'section title' };

const createComponent = (props) => {
  wrapper = shallowMount(InfoSection, {
    propsData: {
      ...defaultProps,
      ...props,
    },
  });
};

const findLoadingIcon = () => wrapper.findComponent(GlLoadingIcon);
const findListItems = () => wrapper.findAll('li');

describe('InfoSection component', () => {
  it('renders the title', () => {
    createComponent();

    expect(wrapper.html()).toContain('section title');
  });

  describe.each`
    loadingState
    ${false}
    ${true}
  `('when loading state is $loadingState', ({ loadingState }) => {
    beforeEach(() => {
      createComponent({ isLoading: loadingState });
    });

    it(`${loadingState ? 'renders' : 'does not render'} the loading icon`, () => {
      expect(findLoadingIcon().exists()).toBe(loadingState);
    });
  });

  describe('when items are provided', () => {
    beforeEach(() => {
      createComponent({
        items: [
          { property: 'hello', value: 'world' },
          { property: 'second', value: 'value' },
        ],
      });
    });

    it('renders each item as a list item', () => {
      expect(findListItems()).toHaveLength(2);
    });

    it('renders the value in the list item', () => {
      const listItemText = findListItems().at(0).text();
      expect(listItemText).toContain('hello');
      expect(listItemText).toContain('world');

      const secondListItemText = findListItems().at(1).text();
      expect(secondListItemText).toContain('second');
      expect(secondListItemText).toContain('value');
    });
  });
});
