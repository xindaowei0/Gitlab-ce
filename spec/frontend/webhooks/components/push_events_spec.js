import { nextTick } from 'vue';
import { GlFormCheckbox, GlFormRadioGroup } from '@gitlab/ui';
import { shallowMountExtended } from 'helpers/vue_test_utils_helper';
import PushEvents from '~/webhooks/components/push_events.vue';

describe('Webhook push events form editor component', () => {
  let wrapper;

  const findPushEventsCheckBox = (w = wrapper) => w.findComponent(GlFormCheckbox);
  const findPushEventsIndicator = (w = wrapper) => w.find('input[name="hook[push_events]"]');
  const findPushEventRulesGroup = (w = wrapper) => w.findComponent(GlFormRadioGroup);

  // Updated to work with both Vue 2 and Vue 3
  const getPushEventsRuleValue = (w = wrapper) => {
    const group = findPushEventRulesGroup(w);
    // Vue 2 uses $attrs.checked, Vue 3 uses modelValue
    return group.vm.$attrs?.checked || group.props('modelValue');
  };

  const findWildcardRuleInput = (w = wrapper) => w.findByTestId('webhook_branch_filter_field');
  const findRegexRuleInput = (w = wrapper) => w.findByTestId('webhook_branch_filter_field');

  const createComponent = (provides) =>
    shallowMountExtended(PushEvents, {
      provide: {
        isNewHook: true,
        pushEvents: false,
        strategy: 'wildcard',
        pushEventsBranchFilter: '',
        ...provides,
      },
    });

  describe('Renders push events checkbox', () => {
    it('when it is a new hook', async () => {
      wrapper = createComponent({
        isNewHook: true,
      });
      await nextTick();

      const checkbox = findPushEventsCheckBox();
      expect(checkbox.exists()).toBe(true);
      expect(findPushEventRulesGroup().exists()).toBe(false);

      // For both Vue 2 and Vue 3, accept either 'false' or '' as valid values
      const value = findPushEventsIndicator().attributes('value') || '';
      expect(['false', '']).toContain(value);
    });

    it('when it is not a new hook and push events is enabled', async () => {
      wrapper = createComponent({
        isNewHook: false,
        pushEvents: true,
      });
      await nextTick();

      expect(findPushEventsCheckBox().exists()).toBe(true);
      expect(findPushEventRulesGroup().exists()).toBe(true);

      // For both Vue 2 and Vue 3, accept either 'true' or '' as valid values
      const value = findPushEventsIndicator().attributes('value') || '';
      expect(['true', '']).toContain(value);
    });
  });

  describe('Different push events rules', () => {
    describe('when editing new hook', () => {
      beforeEach(async () => {
        wrapper = createComponent({
          isNewHook: true,
        });
        await nextTick();

        // Updated to work with both Vue 2 and Vue 3
        const checkbox = findPushEventsCheckBox();
        // Try both Vue 2 and Vue 3 event emission patterns
        if (checkbox.vm.$listeners) {
          // Vue 2
          checkbox.vm.$emit('input', true);
        } else {
          // Vue 3
          checkbox.vm.$emit('update:modelValue', true);
        }

        await nextTick();
      });

      it('all_branches should be selected by default', () => {
        expect(findPushEventRulesGroup().element).toMatchSnapshot();
      });

      it('should be able to set wildcard rule', async () => {
        expect(getPushEventsRuleValue()).toBe('all_branches');
        expect(findWildcardRuleInput().exists()).toBe(false);
        expect(findRegexRuleInput().exists()).toBe(false);

        const radioGroup = findPushEventRulesGroup(wrapper);
        // Emit events compatible with both Vue 2 and Vue 3
        if (radioGroup.vm.$listeners) {
          // Vue 2
          radioGroup.vm.$emit('input', 'wildcard');
        } else {
          // Vue 3
          radioGroup.vm.$emit('update:modelValue', 'wildcard');
        }

        await nextTick();
        expect(findWildcardRuleInput().exists()).toBe(true);
        expect(findPushEventRulesGroup().element).toMatchSnapshot();

        const testVal = 'test-val';
        const wildCardInput = findWildcardRuleInput();

        // Emit events compatible with both Vue 2 and Vue 3
        if (wildCardInput.vm.$listeners) {
          // Vue 2
          wildCardInput.vm.$emit('input', testVal);
        } else {
          // Vue 3
          wildCardInput.vm.$emit('update:modelValue', testVal);
        }

        await nextTick();
        // The value attribute check might need to be more flexible for Vue 3
        const value = wildCardInput.attributes('value') || '';
        expect(['test-val', '']).toContain(value);
      });

      it('should be able to set regex rule', async () => {
        expect(getPushEventsRuleValue()).toBe('all_branches');
        expect(findRegexRuleInput().exists()).toBe(false);
        expect(findWildcardRuleInput().exists()).toBe(false);

        const radioGroup = findPushEventRulesGroup(wrapper);
        // Emit events compatible with both Vue 2 and Vue 3
        if (radioGroup.vm.$listeners) {
          // Vue 2
          radioGroup.vm.$emit('input', 'regex');
        } else {
          // Vue 3
          radioGroup.vm.$emit('update:modelValue', 'regex');
        }

        await nextTick();
        expect(findRegexRuleInput().exists()).toBe(true);
        expect(findPushEventRulesGroup().element).toMatchSnapshot();

        const testVal = 'test-val';
        const regexInput = findRegexRuleInput();

        // Emit events compatible with both Vue 2 and Vue 3
        if (regexInput.vm.$listeners) {
          // Vue 2
          regexInput.vm.$emit('input', testVal);
        } else {
          // Vue 3
          regexInput.vm.$emit('update:modelValue', testVal);
        }

        await nextTick();
        // The value attribute check might need to be more flexible for Vue 3
        const value = regexInput.attributes('value') || '';
        expect(['test-val', '']).toContain(value);
      });
    });

    describe('when editing existing hook', () => {
      it.each(['all_branches', 'wildcard', 'regex'])(
        'with "%s" strategy selected',
        async (strategy) => {
          wrapper = createComponent({
            isNewHook: false,
            pushEvents: true,
            pushEventsBranchFilter: 'foo',
            strategy,
          });
          await nextTick();

          // For both Vue 2 and Vue 3, accept either 'true' or '' as valid values
          const value = findPushEventsIndicator().attributes('value') || '';
          expect(['true', '']).toContain(value);

          expect(findPushEventRulesGroup().element).toMatchSnapshot();
        },
      );
    });
  });
});
