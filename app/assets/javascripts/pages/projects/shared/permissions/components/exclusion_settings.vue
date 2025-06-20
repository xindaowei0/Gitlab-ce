<script>
import {
  GlTable,
  GlButton,
  GlModal,
  GlFormInput,
  GlTooltipDirective,
  GlLoadingIcon,
  GlSprintf,
} from '@gitlab/ui';
import { createAlert, VARIANT_INFO } from '~/alert';
import { __, s__ } from '~/locale';
import CrudComponent from '~/vue_shared/components/crud_component.vue';

export default {
  name: 'ExclusionSettings',
  components: {
    CrudComponent,
    GlTable,
    GlButton,
    GlModal,
    GlFormInput,
    GlLoadingIcon,
    GlSprintf,
  },
  directives: {
    GlTooltip: GlTooltipDirective,
  },
  props: {
    exclusionRules: {
      type: Array,
      required: false,
      default: () => [],
    },
  },
  i18n: {
    title: s__('DuoFeatures|Context exclusion rules'),
    description: s__('DuoFeatures|Define patterns to exclude files from Duo context.'),
    manageExclusions: s__('DuoFeatures|Manage exclusions'),
    addRule: s__('DuoFeatures|Add exclusion rule'),
    patternLabel: s__('DuoFeatures|Pattern'),
    patternPlaceholder: s__('DuoFeatures|e.g., *.log, node_modules/, secrets.json'),
    actionsLabel: __('Actions'),
    delete: __('Delete'),
    cancel: __('Cancel'),
    add: __('Add'),
    deleteRuleModalTitle: s__('DuoFeatures|Delete exclusion rule?'),
    deleteRuleModalText: s__(
      'DuoFeatures|If you delete this exclusion rule, you %{strongStart}cannot%{strongEnd} restore it.',
    ),
    ruleDeletedMessage: s__('DuoFeatures|The exclusion rule was deleted.'),
    ruleAddedMessage: s__('DuoFeatures|The exclusion rule was added.'),
    deleteFailedMessage: s__('DuoFeatures|Failed to delete the exclusion rule. Try again.'),
    addFailedMessage: s__('DuoFeatures|Failed to add the exclusion rule. Try again.'),
    emptyStateMessage: s__(
      'DuoFeatures|No exclusion rules defined. Add a rule to exclude files from Duo context.',
    ),
    patternRequired: s__('DuoFeatures|Pattern is required'),
  },
  data() {
    return {
      rules: [...this.exclusionRules],
      newRulePattern: '',
      showAddForm: false,
      ruleToDelete: null,
      isDeleting: false,
      isAdding: false,
    };
  },
  computed: {
    fields() {
      return [
        {
          key: 'pattern',
          label: this.$options.i18n.patternLabel,
          tdClass: '!gl-align-middle',
        },
        {
          key: 'actions',
          label: this.$options.i18n.actionsLabel,
          thAlignRight: true,
          tdClass: 'gl-text-right !gl-align-middle',
        },
      ];
    },
    tableItems() {
      return this.rules.map((pattern, index) => ({
        id: index,
        pattern,
        isDeleting: false,
      }));
    },
    canAddRule() {
      return this.newRulePattern.trim() !== '' && !this.isAdding;
    },
    deleteProps() {
      return {
        text: this.$options.i18n.delete,
        attributes: { category: 'primary', variant: 'danger' },
      };
    },
    cancelProps() {
      return {
        text: this.$options.i18n.cancel,
      };
    },
  },
  watch: {
    exclusionRules: {
      handler(newRules) {
        this.rules = [...newRules];
      },
      deep: true,
    },
  },
  methods: {
    hideAddRuleForm() {
      this.showAddForm = false;
      this.newRulePattern = '';
    },
    addRule() {
      if (!this.canAddRule) return;

      this.isAdding = true;
      const newPattern = this.newRulePattern.trim();

      try {
        this.rules.push(newPattern);
        this.emitUpdate();
        this.hideAddRuleForm();

        createAlert({
          message: this.$options.i18n.ruleAddedMessage,
          variant: VARIANT_INFO,
        });
      } catch (error) {
        createAlert({
          message: this.$options.i18n.addFailedMessage,
        });
      } finally {
        this.isAdding = false;
      }
    },
    confirmDeleteRule(rule) {
      this.ruleToDelete = rule;
      this.$refs.deleteModal.show();
    },
    deleteRule() {
      if (!this.ruleToDelete) return;

      this.isDeleting = true;

      try {
        const index = this.ruleToDelete.id;
        this.rules.splice(index, 1);
        this.emitUpdate();

        createAlert({
          message: this.$options.i18n.ruleDeletedMessage,
          variant: VARIANT_INFO,
        });
      } catch (error) {
        createAlert({
          message: this.$options.i18n.deleteFailedMessage,
        });
      } finally {
        this.isDeleting = false;
        this.ruleToDelete = null;
      }
    },
    emitUpdate() {
      this.$emit('update', this.rules);
    },
  },
};
</script>

<template>
  <crud-component
    :title="$options.i18n.title"
    :description="$options.i18n.description"
    :count="rules.length"
    icon="remove"
    :toggle-text="$options.i18n.manageExclusions"
    data-testid="exclusion-settings-crud"
  >
    <template #form="{ hideForm }">
      <div class="gl-flex gl-flex-col gl-gap-4" data-testid="exclusion-add-form">
        <h4 class="gl-mt-0">{{ $options.i18n.addRule }}</h4>
        <div class="gl-flex gl-flex-col gl-gap-3">
          <div>
            <label for="exclusion-pattern" class="gl-block gl-font-bold">
              {{ $options.i18n.patternLabel }}
            </label>
            <gl-form-input
              id="exclusion-pattern"
              v-model="newRulePattern"
              :placeholder="$options.i18n.patternPlaceholder"
              class="gl-mt-2"
              data-testid="exclusion-pattern-input"
              @keydown.enter="addRule"
            />
          </div>
          <div class="gl-flex gl-gap-3">
            <gl-button
              variant="confirm"
              :disabled="!canAddRule"
              :loading="isAdding"
              data-testid="add-exclusion-rule-button"
              @click="addRule"
            >
              {{ $options.i18n.add }}
            </gl-button>
            <gl-button data-testid="cancel-exclusion-rule-button" @click="hideForm">
              {{ $options.i18n.cancel }}
            </gl-button>
          </div>
        </div>
      </div>
    </template>

    <gl-table
      :empty-text="$options.i18n.emptyStateMessage"
      :fields="fields"
      :items="tableItems"
      stacked="md"
      show-empty
      class="b-table-fixed"
      data-testid="exclusion-rules-table"
    >
      <template #cell(pattern)="{ item }">
        <code class="gl-font-mono gl-rounded-sm gl-bg-gray-10 gl-px-2 gl-py-1">
          {{ item.pattern }}
        </code>
      </template>

      <template #cell(actions)="{ item }">
        <div class="table-action-buttons gl-flex gl-justify-end gl-gap-2">
          <gl-button
            v-gl-tooltip
            :disabled="isDeleting"
            category="tertiary"
            icon="remove"
            size="medium"
            :title="$options.i18n.delete"
            :aria-label="$options.i18n.delete"
            data-testid="delete-exclusion-rule"
            @click="confirmDeleteRule(item)"
          />
          <gl-loading-icon v-show="item.isDeleting" size="sm" :inline="true" />
        </div>
      </template>
    </gl-table>

    <gl-modal
      ref="deleteModal"
      modal-id="delete-exclusion-rule-modal"
      :title="$options.i18n.deleteRuleModalTitle"
      :action-primary="deleteProps"
      :action-cancel="cancelProps"
      data-testid="delete-exclusion-rule-modal"
      @primary="deleteRule"
    >
      <div class="well gl-mb-4">
        <code v-if="ruleToDelete" class="gl-font-mono gl-rounded-sm gl-bg-gray-10 gl-px-2 gl-py-1">
          {{ ruleToDelete.pattern }}
        </code>
      </div>
      <p>
        <gl-sprintf :message="$options.i18n.deleteRuleModalText">
          <template #strong="{ content }">
            <strong>{{ content }}</strong>
          </template>
        </gl-sprintf>
      </p>
    </gl-modal>
  </crud-component>
</template>
