import Vue from 'vue';
import { mount, shallowMount } from '@vue/test-utils';
import PaginatedList from '~/vue_shared/components/paginated_list.vue';

describe('Resizable Chart Container', () => {
  let template;

  beforeAll(() => {
    template = `
      <div class="slot" slot-scope="{ listItem }">
        <span class="item">Item Name: {{listItem.name}}</span>
      </div>
    `;
  });

  describe('Searchless states', () => {
    it('renders the list in an empty state', () => {
      const wrapper = shallowMount(PaginatedList, {
        scopedSlots: {
          default: template,
        },
        propsData: {
          list: [],
        },
      });
      expect(wrapper.findAll('.item').length).toEqual(0);
      expect(wrapper.findAll('.empty-message').length).toEqual(1);
      expect(wrapper.element).toMatchSnapshot();
      wrapper.destroy();
    });

    it('renders the list in an empty state with a custom empty message', () => {
      const msg = 'List is passed in empty';

      const wrapper = shallowMount(PaginatedList, {
        scopedSlots: {
          default: template,
        },
        propsData: {
          list: [],
          emptyMessage: msg,
        },
      });
      expect(wrapper.findAll('.item').length).toEqual(0);
      expect(wrapper.find('.empty-message').text()).toEqual(msg);
      expect(wrapper.element).toMatchSnapshot();
      wrapper.destroy();
    });

    it('renders the list with nested items', () => {
      const wrapper = shallowMount(PaginatedList, {
        propsData: {
          list: [{ name: 'foo' }, { name: 'bar' }],
        },
        scopedSlots: {
          default: template,
        },
      });
      expect(wrapper.findAll('.item').length).toEqual(2);
      expect(wrapper.element).toMatchSnapshot();
      wrapper.destroy();
    });
  });

  describe('Search states', () => {
    let wrapper;

    beforeEach(() => {
      wrapper = shallowMount(PaginatedList, {
        propsData: {
          list: [{ name: 'foo' }, { name: 'bar' }, { name: 'baz' }],
        },
        scopedSlots: {
          default: template,
        },
      });
    });

    afterEach(() => {
      wrapper.destroy();
    });

    it('renders the list flitered by search results', () => {
      wrapper.vm.queryStr = 'ba';

      return Vue.nextTick().then(() => {
        expect(wrapper.findAll('.item').length).toEqual(2);
        expect(wrapper.element).toMatchSnapshot();
        wrapper.destroy();
      });
    });

    it('renders the default empty search message when there are no search results', () => {
      wrapper.vm.queryStr = 'qux';

      return Vue.nextTick().then(() => {
        expect(wrapper.findAll('.item').length).toEqual(0);
        expect(wrapper.findAll('.empty-search').length).toEqual(1);
        expect(wrapper.element).toMatchSnapshot();
        wrapper.destroy();
      });
    });

    it('renders the custom empty search message when there are no search results', () => {
      const msg = 'Custom empty message';

      const wrapperMsg = shallowMount(PaginatedList, {
        propsData: {
          list: [{ name: 'foo' }, { name: 'bar' }, { name: 'baz' }],
          emptySearchMessage: msg,
        },
        scopedSlots: {
          default: template,
        },
      });

      wrapperMsg.vm.queryStr = 'qux';

      return Vue.nextTick().then(() => {
        expect(wrapperMsg.findAll('.item').length).toEqual(0);
        expect(wrapperMsg.find('.empty-search').text()).toEqual(msg);
        expect(wrapperMsg.element).toMatchSnapshot();
        wrapperMsg.destroy();
      });
    });
  });

  describe('Pagination', () => {
    const list = [
      { name: 'foo' },
      { name: 'bar' },
      { name: 'baz' },
      { name: 'qux' },
      { name: 'quux' },
      { name: 'corge' },
      { name: 'grault' },
      { name: 'garply' },
      { name: 'waldo' },
      { name: 'fred' },
      { name: 'xyzzy' },
      { name: 'plugh' },
      { name: 'thud' },
    ];

    it('renders 10 items for a default page size of 10, 13 total and renders pagination', () => {
      const wrapper = mount(PaginatedList, {
        propsData: {
          list,
        },
        scopedSlots: {
          default: template,
        },
      });

      expect(wrapper.findAll('.item').length).toEqual(10);
      expect(wrapper.findAll('.gl-pagination').length).toEqual(1);
      expect(wrapper.element).toMatchSnapshot();
      wrapper.destroy();
    });

    it('renders 13 items for a default page size of 20, 13 total items, and does not render pagination', () => {
      const wrapper = mount(PaginatedList, {
        propsData: {
          list,
          perPage: 20,
        },
        scopedSlots: {
          default: template,
        },
      });

      expect(wrapper.findAll('.item').length).toEqual(13);
      expect(wrapper.findAll('.gl-pagination').length).toEqual(0);
      expect(wrapper.element).toMatchSnapshot();
      wrapper.destroy();
    });

    it('renders 5 items on page 1 for a page size of 5, 13 total itmes and renders pagination', () => {
      const wrapper = mount(PaginatedList, {
        propsData: {
          list,
          perPage: 5,
        },
        scopedSlots: {
          default: template,
        },
      });

      expect(wrapper.findAll('.item').length).toEqual(5);
      expect(wrapper.findAll('.gl-pagination').length).toEqual(1);

      expect(wrapper.element).toMatchSnapshot();
      wrapper.destroy();
    });

    it('renders 3 items on page 2 with default page size of 10 and 13 total items', () => {
      const wrapper = shallowMount(PaginatedList, {
        propsData: {
          list,
          page: 2,
        },
        scopedSlots: {
          default: template,
        },
      });

      expect(wrapper.findAll('.item').length).toEqual(3);
      expect(wrapper.element).toMatchSnapshot();
      wrapper.destroy();
    });

    it('renders 1 item on page 7 with page eize of 2 and 13 total items', () => {
      const wrapper = shallowMount(PaginatedList, {
        propsData: {
          list,
          page: 7,
          perPage: 2,
        },
        scopedSlots: {
          default: template,
        },
      });

      expect(wrapper.findAll('.item').length).toEqual(1);
      expect(wrapper.element).toMatchSnapshot();
      wrapper.destroy();
    });
  });

  describe('props', () => {
    describe('filterable', () => {
      it('has search enabled by default', () => {
        const wrapper = mount(PaginatedList, {
          scopedSlots: {
            default: template,
          },
          propsData: {
            list: [],
          },
        });

        expect(wrapper.findAll('[aria-label="Search"]').length).toEqual(1);

        wrapper.destroy();
      });

      it('has search disabled when filterable prop set to false', () => {
        const wrapper = mount(PaginatedList, {
          scopedSlots: {
            default: template,
          },
          propsData: {
            list: [],
            filterable: false,
          },
        });

        expect(wrapper.findAll('[aria-label="Search"]').length).toEqual(0);

        wrapper.destroy();
      });
    });

    describe('filterKey', () => {
      it('filters on default "name" key', () => {
        const wrapper = shallowMount(PaginatedList, {
          scopedSlots: {
            default: template,
          },
          propsData: {
            list: [{ name: 'foo' }, { name: 'bar' }],
          },
        });

        wrapper.vm.queryStr = 'ba';

        return Vue.nextTick().then(() => {
          expect(wrapper.findAll('.item').length).toEqual(1);
          wrapper.destroy();
        });
      });

      it('filters on provided "myKey" key', () => {
        const wrapper = shallowMount(PaginatedList, {
          scopedSlots: {
            default: template,
          },
          propsData: {
            list: [{ myKey: 'foo' }, { myKey: 'bar' }],
            filterKey: 'myKey',
          },
        });

        wrapper.vm.queryStr = 'ba';

        return Vue.nextTick().then(() => {
          expect(wrapper.findAll('.item').length).toEqual(1);
          wrapper.destroy();
        });
      });
    });
  });
});
