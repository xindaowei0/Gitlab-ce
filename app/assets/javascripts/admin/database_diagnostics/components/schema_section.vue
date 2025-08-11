<script>
import { GlButton, GlCard, GlIcon, GlBadge, GlAlert } from '@gitlab/ui';
import { s__ } from '~/locale';

const CATEGORY_CONFIG = {
  missing: {
    icon: 'warning',
    variant: 'warning',
    bgClass: 'gl-bg-orange-50',
  },
  extra: {
    icon: 'information-o',
    variant: 'info',
    bgClass: 'gl-bg-blue-50',
  },
  invalid: {
    icon: 'error',
    variant: 'danger',
    bgClass: 'gl-bg-red-50',
  },
  inconsistent: {
    icon: 'warning-solid',
    variant: 'warning',
    bgClass: 'gl-bg-orange-50',
  },
};

export default {
  name: 'SchemaSection',
  components: {
    GlButton,
    GlCard,
    GlIcon,
    GlBadge,
    GlAlert,
  },
  props: {
    title: {
      type: String,
      required: true,
    },
    sectionKey: {
      type: String,
      required: true,
    },
    issues: {
      type: Object,
      default: () => ({}),
      required: false,
    },
    isExpanded: {
      type: Boolean,
      default: false,
      required: false,
    },
  },
  computed: {
    headerClasses() {
      return 'gl-flex gl-items-center gl-justify-between';
    },
    titleClasses() {
      return 'gl-flex gl-items-center';
    },
    categoryHeaderClasses() {
      return 'gl-flex gl-items-center gl-mb-2';
    },
    hasIssues() {
      return Object.values(this.issues).some(
        (categoryIssues) => Array.isArray(categoryIssues) && categoryIssues.length > 0,
      );
    },
    totalIssueCount() {
      return Object.values(this.issues).reduce((total, categoryIssues) => {
        return total + (Array.isArray(categoryIssues) ? categoryIssues.length : 0);
      }, 0);
    },
    iconStatus() {
      return {
        icon: this.hasIssues ? 'warning' : 'check-circle-filled',
        variant: this.hasIssues ? 'warning' : 'success',
      };
    },
    issueCategories() {
      return Object.entries(this.issues)
        .filter(([, issues]) => Array.isArray(issues) && issues.length > 0)
        .map(([category, issues]) => ({
          key: category,
          name: category,
          issues,
          config: CATEGORY_CONFIG[category] || CATEGORY_CONFIG.missing,
        }));
    },
  },
  methods: {
    toggleSection() {
      this.$emit('toggle', this.sectionKey);
    },
    getCategoryDisplayName(category) {
      const displayNames = {
        missing: s__('DatabaseDiagnostics|Missing'),
        extra: s__('DatabaseDiagnostics|Extra'),
        invalid: s__('DatabaseDiagnostics|Invalid'),
        inconsistent: s__('DatabaseDiagnostics|Inconsistent'),
      };
      return displayNames[category] || category;
    },
    s__,
  },
};
</script>

<template>
  <gl-card class="gl-mt-3">
    <template #header>
      <div :class="headerClasses">
        <div :class="titleClasses">
          <gl-icon :name="iconStatus.icon" class="gl-mr-2" />
          <strong>{{ title }}</strong>
          <gl-badge v-if="hasIssues" variant="warning" class="gl-ml-2">
            {{ totalIssueCount }}
          </gl-badge>
        </div>
        <gl-button
          v-if="hasIssues"
          category="tertiary"
          size="small"
          class="gl-m-2 gl-px-3 gl-py-2"
          @click="toggleSection"
        >
          <gl-icon :name="isExpanded ? 'chevron-up' : 'chevron-down'" :size="16" class="gl-mr-2" />
          {{ s__('DatabaseDiagnostics|Details') }}
        </gl-button>
      </div>
    </template>

    <!-- Show categorized issues when expanded -->
    <div v-if="isExpanded && hasIssues" class="gl-p-3">
      <div v-for="category in issueCategories" :key="category.key" class="gl-mb-4 last:gl-mb-0">
        <!-- Category Header -->
        <div :class="categoryHeaderClasses">
          <gl-icon :name="category.config.icon" :size="14" class="gl-mr-2" />
          <strong class="gl-text-sm gl-text-gray-700">{{
            getCategoryDisplayName(category.key)
          }}</strong>
          <gl-badge :variant="category.config.variant" size="sm" class="gl-ml-2">
            {{ category.issues.length }}
          </gl-badge>
        </div>

        <!-- Category Issues -->
        <div
          :class="[
            'gl-rounded-base gl-border-1 gl-border-solid gl-border-gray-200 gl-p-3',
            category.config.bgClass,
          ]"
        >
          <div
            v-for="(issue, index) in category.issues"
            :key="index"
            class="gl-mb-2 gl-flex gl-items-center gl-text-sm last:gl-mb-0"
          >
            <gl-icon
              :name="category.config.icon"
              :size="12"
              class="gl-mr-2 gl-mt-1 gl-flex-shrink-0"
            />
            <span class="gl-flex-grow">{{ issue }}</span>
          </div>
        </div>
      </div>
    </div>

    <!-- Show success message when no issues -->
    <gl-alert v-else-if="!hasIssues" variant="success" :dismissible="false">
      {{ s__('DatabaseDiagnostics|No issues detected.') }}
    </gl-alert>
  </gl-card>
</template>
