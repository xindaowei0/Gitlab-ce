import { shallowMount } from '@vue/test-utils';
import { nextTick } from 'vue';
import { GlBadge, GlButtonGroup, GlButton, GlSearchBoxByType } from '@gitlab/ui';
import TreeList from '~/repository/file_tree_browser/components/tree_list.vue';

describe('TreeList', () => {
  let wrapper;

  const findBadge = () => wrapper.findComponent(GlBadge);
  const findButtonGroup = () => wrapper.findComponent(GlButtonGroup);
  const findListViewButton = () => wrapper.findAllComponents(GlButton).at(0);
  const findTreeViewButton = () => wrapper.findAllComponents(GlButton).at(1);
  const findSearchBox = () => wrapper.findComponent(GlSearchBoxByType);
  const findNoFilesMessage = () => wrapper.find('p.text-center');

  const createComponent = (props = {}) => {
    wrapper = shallowMount(TreeList, {
      propsData: { totalFilesCount: 5, ...props },
    });
  };

  beforeEach(() => createComponent());

  it('renders the header and file count badge', () => {
    expect(wrapper.find('h5').text()).toBe('Files');
    expect(findBadge().exists()).toBe(true);
    expect(findBadge().text()).toBe('5');
  });

  it('renders list and tree view buttons', () => {
    expect(findButtonGroup().exists()).toBe(true);

    expect(findListViewButton().exists()).toBe(true);
    expect(findTreeViewButton().exists()).toBe(true);

    expect(findListViewButton().props('selected')).toBe(true);
    expect(findTreeViewButton().props('selected')).toBe(false);
  });

  it('updates renderTreeList when tree view button is clicked', async () => {
    findTreeViewButton().vm.$emit('click');
    await nextTick();

    expect(wrapper.vm.renderTreeList).toBe(true);
    expect(findTreeViewButton().props('selected')).toBe(true);
    expect(findListViewButton().props('selected')).toBe(false);
  });

  it('updates renderTreeList when list view button is clicked', async () => {
    findListViewButton().vm.$emit('click');
    await nextTick();

    expect(wrapper.vm.renderTreeList).toBe(false);
    expect(findListViewButton().props('selected')).toBe(true);
    expect(findTreeViewButton().props('selected')).toBe(false);
  });

  it('renders search box', () => {
    expect(findSearchBox().exists()).toBe(true);
  });

  it('renders empty state message when no files are available', () => {
    expect(findNoFilesMessage().text().trim()).toBe('No files found');
  });
});
