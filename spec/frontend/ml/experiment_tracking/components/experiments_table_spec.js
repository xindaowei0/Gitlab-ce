import { mount } from '@vue/test-utils';
import { GlTable, GlLink, GlAvatarLink, GlAvatar } from '@gitlab/ui';
import ExperimentsTable from '~/ml/experiment_tracking/components/experiments_table.vue';
import TimeAgoTooltip from '~/vue_shared/components/time_ago_tooltip.vue';
import { experiments } from 'jest/ml/experiment_tracking/graphql_mock_data';

describe('ExperimentsTable', () => {
  let wrapper;

  const createWrapper = (props = {}) => {
    wrapper = mount(ExperimentsTable, {
      propsData: {
        items: experiments,
        ...props,
      },
      stubs: {
        GlTable,
        GlLink,
        GlAvatarLink,
        GlAvatar,
        TimeAgoTooltip,
      },
    });
  };

  const findGlTable = () => wrapper.findComponent(GlTable);
  const findTableRows = () => findGlTable().findAll('tbody tr');
  const findCellInRow = (rowIndex, colIndex) =>
    findTableRows().at(rowIndex).findAll('td').at(colIndex);

  beforeEach(() => {
    createWrapper();
  });

  it('renders the table', () => {
    expect(findGlTable().exists()).toBe(true);
  });

  it('has the correct columns in the table', () => {
    const expectedFields = [
      { key: 'nameColumn', label: 'Name' },
      { key: 'candidateCountColumn', label: 'Number of runs' },
      { key: 'creatorColumn', label: 'Creator' },
      { key: 'lastActivityColumn', label: 'Last activity' },
    ];

    expect(findGlTable().props('fields')).toEqual(expectedFields);
  });

  it('renders the correct number of rows', () => {
    expect(findTableRows().length).toBe(2);
  });

  describe('name column', () => {
    it('renders the experiment name link correctly for first row', () => {
      const nameLink = findCellInRow(0, 0).findComponent(GlLink);

      expect(nameLink.exists()).toBe(true);
      expect(nameLink.attributes('href')).toBe(experiments[0].nameColumn.path);
      expect(nameLink.text()).toBe(experiments[0].nameColumn.name);
    });

    it('renders the experiment name link correctly for second row', () => {
      const nameLink = findCellInRow(1, 0).findComponent(GlLink);

      expect(nameLink.exists()).toBe(true);
      expect(nameLink.attributes('href')).toBe(experiments[1].nameColumn.path);
      expect(nameLink.text()).toBe(experiments[1].nameColumn.name);
    });
  });

  describe('number of runs column', () => {
    it('displays the correct number of runs for first row', () => {
      const candidateCountCell = findCellInRow(0, 1);

      expect(candidateCountCell.text()).toBe('10');
    });

    it('displays the correct number of runs for second row', () => {
      const candidateCountCell = findCellInRow(1, 1);

      expect(candidateCountCell.text()).toBe('5');
    });
  });

  describe('creator column', () => {
    it('renders the creator information correctly when creator exists', () => {
      const creatorCell = findCellInRow(0, 2);
      const avatarLink = creatorCell.findComponent(GlAvatarLink);

      expect(avatarLink.exists()).toBe(true);
      expect(avatarLink.attributes('href')).toBe(experiments[0].creatorColumn.webUrl);
      expect(avatarLink.attributes('title')).toBe(experiments[0].creatorColumn.name);
      expect(avatarLink.attributes('data-user-id')).toBe(experiments[0].creatorColumn.iid);

      const avatar = avatarLink.findComponent(GlAvatar);
      expect(avatar.props('src')).toBe(experiments[0].creatorColumn.avatarUrl);
      expect(avatar.props('entityName')).toBe(experiments[0].creatorColumn.name);
      expect(avatar.props('size')).toBe(16);

      expect(creatorCell.text()).toContain(experiments[0].creatorColumn.name);
    });

    it('does not render the creator avatar when creator is null', () => {
      const creatorCell = findCellInRow(1, 2);
      const avatarLink = creatorCell.findComponent(GlAvatarLink);

      expect(avatarLink.exists()).toBe(false);
      expect(creatorCell.text()).toBe('');
    });
  });

  describe('last activity column', () => {
    it('renders the time-ago-tooltip component with correct time for first row', () => {
      const lastActivityCell = findCellInRow(0, 3);
      const timeAgoTooltip = lastActivityCell.findComponent(TimeAgoTooltip);

      expect(timeAgoTooltip.exists()).toBe(true);
      expect(timeAgoTooltip.props('time')).toBe(experiments[0].lastActivityColumn);
    });

    it('renders the time-ago-tooltip component with correct time for second row', () => {
      const lastActivityCell = findCellInRow(1, 3);
      const timeAgoTooltip = lastActivityCell.findComponent(TimeAgoTooltip);

      expect(timeAgoTooltip.exists()).toBe(true);
      expect(timeAgoTooltip.props('time')).toBe(experiments[1].lastActivityColumn);
    });
  });

  describe('with empty items array', () => {
    beforeEach(() => {
      createWrapper({ items: [] });
    });

    it('renders the table with no rows', () => {
      expect(findGlTable().exists()).toBe(true);
      expect(findTableRows().length).toBe(0);
    });
  });
});
