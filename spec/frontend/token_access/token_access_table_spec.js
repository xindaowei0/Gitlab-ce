import { GlButton, GlTableLite, GlIcon, GlLink } from '@gitlab/ui';
import { mountExtended } from 'helpers/vue_test_utils_helper';
import TokenAccessTable from '~/token_access/components/token_access_table.vue';
import ProjectAvatar from '~/vue_shared/components/project_avatar.vue';
import { mockGroups, mockProjects } from './mock_data';

describe('Token access table', () => {
  let wrapper;

  const items = [...mockGroups, ...mockProjects];

  const createComponent = () => {
    wrapper = mountExtended(TokenAccessTable, {
      provide: { fullPath: 'root/ci-project' },
      propsData: { items },
    });
  };

  const findTable = () => wrapper.findComponent(GlTableLite);
  const findDeleteButton = () => wrapper.findComponent(GlButton);
  const findAllTableRows = () => findTable().findAll('tbody tr');
  const findRowIcon = (index) => findAllTableRows().at(index).findComponent(GlIcon);
  const findRowAvatar = (index) => findAllTableRows().at(index).findComponent(ProjectAvatar);
  const findRowLink = (index) => findAllTableRows().at(index).findComponent(GlLink);

  beforeEach(() => createComponent());

  it('displays a table', () => {
    expect(findTable().exists()).toBe(true);
  });

  it('displays the correct amount of table rows', () => {
    expect(findAllTableRows()).toHaveLength(items.length);
  });

  it('delete button emits event with correct item to delete', async () => {
    await findDeleteButton().trigger('click');

    expect(wrapper.emitted('removeItem')).toEqual([[items[0]]]);
  });

  describe.each(items)('for item "$name"', (item) => {
    const index = items.indexOf(item);

    it('displays icon', () => {
      const iconName = mockGroups.includes(item) ? 'group' : 'project';
      expect(findRowIcon(index).props('name')).toBe(iconName);
    });

    it('displays avatar', () => {
      expect(findRowAvatar(index).props('projectName')).toBe(item.name);
    });

    it('displays link', () => {
      expect(findRowLink(index).text()).toBe(item.fullPath);
      expect(findRowLink(index).attributes('href')).toBe(item.webUrl);
    });
  });
});
