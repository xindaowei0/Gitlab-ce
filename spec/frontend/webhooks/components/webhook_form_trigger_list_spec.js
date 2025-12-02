import { nextTick } from 'vue';
import { shallowMountExtended } from 'helpers/vue_test_utils_helper';

import WebhookFormTriggerList from '~/webhooks/components/webhook_form_trigger_list.vue';
import WebhookFormTriggerItem from '~/webhooks/components/webhook_form_trigger_item.vue';
import VulnerabilityEventsTriggerItem from 'ee_component/webhooks/components/vulnerability_events_trigger_item.vue';
import GroupEventsTriggerItems from 'ee_component/webhooks/components/group_events_trigger_items.vue';
import PushEvents from '~/webhooks/components/push_events.vue';
import { TRIGGER_CONFIG } from '~/webhooks/constants';

describe('WebhookFormTriggerList', () => {
  let wrapper;

  const defaultInitialTriggers = {
    tagPushEvents: false,
    noteEvents: false,
    confidentialNoteEvents: false,
    issuesEvents: false,
    confidentialIssuesEvents: false,
    memberEvents: false,
    projectEvents: false,
    subgroupEvents: false,
    mergeRequestsEvents: false,
    jobEvents: false,
    pipelineEvents: false,
    wikiPageEvents: false,
    deploymentEvents: false,
    featureFlagEvents: false,
    releasesEvents: false,
    milestoneEvents: false,
    emojiEvents: false,
    resourceAccessTokenEvents: false,
    vulnerabilityEvents: false,
  };

  const createComponent = ({ props } = {}) => {
    wrapper = shallowMountExtended(WebhookFormTriggerList, {
      propsData: {
        initialTriggers: defaultInitialTriggers,
        hasGroup: false,
        ...props,
      },
    });
  };

  const findAllTriggerItems = () => wrapper.findAllComponents(WebhookFormTriggerItem);
  const findVulnerabilityEventsTrigger = () =>
    wrapper.findComponent(VulnerabilityEventsTriggerItem);
  const findGroupEventsTriggers = () => wrapper.findComponent(GroupEventsTriggerItems);
  const findTriggerByTestId = (triggerName) => wrapper.findByTestId(triggerName);
  const findPushEvents = () => wrapper.findComponent(PushEvents);

  const nthTriggerItem = (n) => {
    return findAllTriggerItems().at(n);
  };
  const nthConfig = (n, configArray) => {
    return configArray[n];
  };

  describe('by default', () => {
    beforeEach(() => {
      createComponent();
    });

    it('renders PushEvents', () => {
      expect(findPushEvents().isVisible()).toBe(true);
      expect(findPushEvents().props()).toMatchObject({
        pushEvents: false,
        strategy: '',
        isNewHook: false,
        pushEventsBranchFilter: '',
      });
    });

    it('renders WebhookFormTriggerItem for each non-group trigger', () => {
      const triggerItems = findAllTriggerItems();
      expect(triggerItems).toHaveLength(TRIGGER_CONFIG.length);
      expect(findVulnerabilityEventsTrigger().exists()).toBe(true);
    });

    it('skips group triggers - member, project, subgroup events', () => {
      expect(findGroupEventsTriggers().exists()).toBe(false);
    });

    it('passes correct props to each WebhookFormTriggerItem', () => {
      const secondTrigger = nthTriggerItem(1);
      const secondConfig = nthConfig(1, TRIGGER_CONFIG);
      const tenthTrigger = nthTriggerItem(9);
      const tenthConfig = nthConfig(9, TRIGGER_CONFIG);

      expect(secondTrigger.props()).toMatchObject({
        inputName: secondConfig.inputName,
        triggerName: secondConfig.triggerName,
        label: secondConfig.label,
        helpText: secondConfig.helpText,
      });

      expect(tenthTrigger.props()).toMatchObject({
        inputName: tenthConfig.inputName,
        triggerName: tenthConfig.triggerName,
        label: tenthConfig.label,
        helpText: tenthConfig.helpText,
      });
    });
  });

  describe('when is group webhook form', () => {
    it('renders GroupEventsTriggerItems', async () => {
      createComponent({ props: { hasGroup: true } });
      await nextTick();

      expect(findAllTriggerItems()).toHaveLength(TRIGGER_CONFIG.length);
      expect(findVulnerabilityEventsTrigger().exists()).toBe(true);
      expect(findGroupEventsTriggers().exists()).toBe(true);

      expect(findVulnerabilityEventsTrigger().props()).toMatchObject({
        initialVulnerabilityTrigger: false,
      });
      expect(findGroupEventsTriggers().props()).toMatchObject({
        initialMemberTrigger: false,
        initialProjectTrigger: false,
        initialSubgroupTrigger: false,
      });
    });
  });

  describe('data binding', () => {
    const customTriggers = {
      ...defaultInitialTriggers,
      tagPushEvents: true,
      issuesEvents: true,
    };

    beforeEach(() => {
      createComponent({ props: { initialTriggers: customTriggers } });
    });

    it('passes correct values to trigger items based on initial state', () => {
      expect(findTriggerByTestId('pipeline-events').props('value')).toBe(false);

      expect(findTriggerByTestId('tag-push-events').props('value')).toBe(true);
      expect(findTriggerByTestId('issues-events').props('value')).toBe(true);
    });

    it('updates internal triggers data when trigger item emits input event', async () => {
      const featureFlagTrigger = findTriggerByTestId('feature-flag-events');
      expect(featureFlagTrigger.props('value')).toBe(false);

      await featureFlagTrigger.vm.$emit('input', true);
      await nextTick();
      expect(featureFlagTrigger.props('value')).toBe(true);

      await featureFlagTrigger.vm.$emit('input', false);
      await nextTick();
      expect(featureFlagTrigger.props('value')).toBe(false);
    });

    it('maintains reactivity when multiple triggers are toggled', async () => {
      const tagPushTrigger = findTriggerByTestId('tag-push-events');
      const issuesTrigger = findTriggerByTestId('issues-events');

      const pipelineTrigger = findTriggerByTestId('pipeline-events');

      tagPushTrigger.vm.$emit('input', false);
      await nextTick();

      issuesTrigger.vm.$emit('input', false);
      await nextTick();

      pipelineTrigger.vm.$emit('input', true);
      await nextTick();

      expect(tagPushTrigger.props('value')).toBe(false);
      expect(wrapper.vm.triggers.issuesEvents).toBe(false);
      expect(wrapper.vm.triggers.pipelineEvents).toBe(true);
    });
  });
});
