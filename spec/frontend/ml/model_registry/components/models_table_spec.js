import { mount } from '@vue/test-utils';
import { GlTable, GlLink, GlAvatarLink, GlAvatar } from '@gitlab/ui';
import ModelsTable from '~/ml/model_registry/components/models_table.vue';
import { modelWithOneVersion } from '../graphql_mock_data';

describe('ModelsTable', () => {
  let wrapper;

  const items = [modelWithOneVersion];

  const createWrapper = (props = {}) => {
    wrapper = mount(ModelsTable, {
      propsData: {
        items,
        ...props,
      },
    });
  };

  const findGlTable = () => wrapper.findComponent(GlTable);
  const findTableRows = () => findGlTable().findAll('tbody tr');

  beforeEach(() => {
    createWrapper();
  });

  it('renders the table', () => {
    expect(findGlTable().exists()).toBe(true);
  });

  it('has the correct columns in the table', () => {
    expect(findGlTable().props('fields')).toEqual([
      { key: 'name', label: 'Model name', thClass: 'gl-w-1/4' },
      { key: 'latestVersion', label: 'Latest version', thClass: 'gl-w-1/4' },
      { key: 'author', label: 'Author', thClass: 'gl-w-1/4' },
      { key: 'createdAt', label: 'Created', thClass: 'gl-w-1/4' },
    ]);
  });

  it('renders the correct number of rows', () => {
    expect(findTableRows().length).toBe(1);
  });

  it('renders the model name link correctly', () => {
    const nameLink = findTableRows().at(0).findComponent(GlLink);
    expect(nameLink.exists()).toBe(true);
    expect(nameLink.attributes('href')).toBe(items[0]._links.showPath);
    expect(nameLink.text()).toBe(items[0].name);
  });

  it('renders the latest version information correctly', () => {
    const versionCell = findTableRows().at(0).findAll('td').at(1);
    const versionLink = versionCell.findComponent(GlLink);
    expect(versionLink.exists()).toBe(true);
    expect(versionLink.attributes('href')).toBe(items[0].latestVersion._links.showPath);
    expect(versionLink.text()).toBe(items[0].latestVersion.version);
    expect(versionCell.text().replace(/\s+/g, ' ').trim()).toContain(
      `${items[0].latestVersion.version} · ${items[0].versionCount} version`,
    );
  });

  it('renders the author information correctly', () => {
    const avatarLink = findTableRows().at(0).findComponent(GlAvatarLink);
    expect(avatarLink.exists()).toBe(true);
    expect(avatarLink.attributes('href')).toBe(items[0].author.webUrl);
    expect(avatarLink.attributes('title')).toBe(items[0].author.name);
    const avatar = avatarLink.findComponent(GlAvatar);
    expect(avatar.exists()).toBe(true);
    expect(avatar.attributes('src')).toBe(items[0].author.avatarUrl);
    expect(avatarLink.text()).toContain(items[0].author.name);
  });
});
