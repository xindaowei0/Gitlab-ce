import { mount } from '@vue/test-utils';
import { GlTable, GlLink, GlButton, GlPagination } from '@gitlab/ui';
import AgentConfigsTable from '~/clusters_list/components/agent_configs_table.vue';

describe('AgentConfigsTable', () => {
  let wrapper;

  const defaultProps = {
    configs: [
      { name: 'agent-1', path: 'path/to/agent-1', webPath: '/agent-1' },
      { name: 'agent-2', path: 'path/to/agent-2', webPath: '/agent-2' },
    ],
  };

  const createComponent = ({ props = {}, canAddCluster = true } = {}) => {
    wrapper = mount(AgentConfigsTable, {
      propsData: {
        ...defaultProps,
        ...props,
      },
      provide: {
        canAddCluster,
      },
    });
  };

  const findTable = () => wrapper.findComponent(GlTable);
  const findTableRows = () => findTable().findAll('tbody > tr');
  const findRowLink = (at) => findTableRows().at(at).findComponent(GlLink);
  const findAllButtons = () => wrapper.findAllComponents(GlButton);
  const findPagination = () => wrapper.findComponent(GlPagination);

  it('renders table with correct props', () => {
    createComponent();

    expect(findTableRows()).toHaveLength(2);
    expect(findTable().props('fields')).toHaveLength(2);
  });

  it('renders configuration links correctly', () => {
    createComponent();

    expect(findRowLink(0).attributes('href')).toBe('/agent-1');
    expect(findRowLink(0).text()).toBe('path/to/agent-1');

    expect(findRowLink(1).attributes('href')).toBe('/agent-2');
    expect(findRowLink(1).text()).toBe('path/to/agent-2');
  });

  it('renders register buttons when canAddCluster is true', () => {
    createComponent();

    expect(findAllButtons()).toHaveLength(2);
    expect(findAllButtons().at(0).text()).toBe('Register an agent');
  });

  it("doesn't render register buttons when canAddCluster is false", () => {
    createComponent({ canAddCluster: false });

    expect(findAllButtons()).toHaveLength(0);
  });

  describe('pagination', () => {
    it('shows pagination when configs length exceeds limit', () => {
      const manyConfigs = Array(21)
        .fill()
        .map((_, i) => ({
          name: `agent-${i}`,
          path: `path/to/agent-${i}`,
          webPath: `/agent-${i}`,
        }));

      createComponent({ props: { configs: manyConfigs } });

      expect(findPagination().exists()).toBe(true);
    });

    it('does not show pagination when maxConfigs is set', () => {
      createComponent({ props: { maxConfigs: 5 } });

      expect(wrapper.findComponent(GlPagination).exists()).toBe(false);
    });
  });

  describe('register functionality', () => {
    it('emits registerAgent event with correct agent name', async () => {
      createComponent();

      const firstButton = findAllButtons().at(0);
      await firstButton.vm.$emit('click');

      expect(wrapper.emitted('registerAgent')[0]).toEqual(['agent-1']);
    });
  });
});
