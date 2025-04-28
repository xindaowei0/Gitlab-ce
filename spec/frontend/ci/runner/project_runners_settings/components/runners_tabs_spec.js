import { shallowMount } from '@vue/test-utils';
import { GlTabs } from '@gitlab/ui';
import { INSTANCE_TYPE, GROUP_TYPE, PROJECT_TYPE } from '~/ci/runner/constants';
import RunnersTabs from '~/ci/runner/project_runners_settings/components/runners_tabs.vue';
import RunnersTab from '~/ci/runner/project_runners_settings/components/runners_tab.vue';

describe('RunnersTabs', () => {
  let wrapper;

  const createComponent = (props = {}) => {
    wrapper = shallowMount(RunnersTabs, {
      propsData: {
        projectFullPath: 'group/project',
        ...props,
      },
      stubs: {
        GlTabs,
      },
    });
  };

  const findTabs = () => wrapper.findComponent(GlTabs);
  const findRunnerTabs = () => wrapper.findAllComponents(RunnersTab);
  const findRunnerTabAt = (i) => findRunnerTabs().at(i);

  beforeEach(() => {
    createComponent();
  });

  it('renders tabs container', () => {
    expect(findTabs().exists()).toBe(true);
  });

  it('renders three runner tabs with correct types', () => {
    expect(findRunnerTabs()).toHaveLength(3);

    expect(findRunnerTabAt(0).props()).toMatchObject({
      title: 'Project',
      runnerType: PROJECT_TYPE,
      projectFullPath: 'group/project',
    });
    expect(findRunnerTabAt(0).text()).toBe(
      'No project runners found, you can create one by selecting "New project runner".',
    );

    expect(findRunnerTabAt(1).props()).toMatchObject({
      title: 'Group',
      runnerType: GROUP_TYPE,
      projectFullPath: 'group/project',
    });
    expect(findRunnerTabAt(1).text()).toBe('No group runners found.');

    expect(findRunnerTabAt(2).props()).toMatchObject({
      title: 'Instance',
      runnerType: INSTANCE_TYPE,
      projectFullPath: 'group/project',
    });
    expect(findRunnerTabAt(2).text()).toBe('No instance runners found.');
  });

  it('emits error events from tabs', () => {
    const error = new Error('Test error');
    findRunnerTabs().at(0).vm.$emit('error', error);

    expect(wrapper.emitted().error[0]).toEqual([error]);

    findRunnerTabs().at(1).vm.$emit('error', error);

    expect(wrapper.emitted().error[1]).toEqual([error]);

    findRunnerTabs().at(2).vm.$emit('error', error);

    expect(wrapper.emitted().error[2]).toEqual([error]);
  });
});
