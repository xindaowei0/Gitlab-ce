<script>
import { 
  GlIcon, 
  GlButton, 
  GlBadge, 
  GlProgressBar 
} from '@gitlab/ui';

export default {
  name: 'SuggestionCard',
  components: {
    GlIcon,
    GlButton,
    GlBadge,
    GlProgressBar,
  },
  props: {
    suggestion: {
      type: Object,
      required: true,
    },
  },
  data() {
    return {
      loadingActions: new Set(),
    };
  },
  computed: {
    cardClasses() {
      return {
        'gl-border-gray-200': !this.suggestion.isUrgent,
        'gl-border-red-500': this.suggestion.isUrgent,
        'gl-bg-red-50': this.suggestion.isUrgent,
        'suggestion-card--hoverable': !this.suggestion.isRunning,
      };
    },
    iconClasses() {
      return {
        'gl-text-blue-500': this.suggestion.type === 'optimization',
        'gl-text-red-500': this.suggestion.type === 'issue',
        'gl-text-green-500': this.suggestion.type === 'enhancement',
        'gl-text-orange-500': this.suggestion.type === 'warning',
      };
    },
  },
  methods: {
    handleCardClick() {
      if (this.suggestion.defaultAction && !this.suggestion.isRunning) {
        this.handleActionClick(this.suggestion.defaultAction);
      }
    },
    handleActionClick(action) {
      this.loadingActions.add(action.id);
      
      this.$emit('apply', {
        suggestionId: this.suggestion.id,
        action: action,
        createTask: action.createTask || false,
      });

      setTimeout(() => {
        this.loadingActions.delete(action.id);
      }, 2000);
    },
    isActionLoading(actionId) {
      return this.loadingActions.has(actionId);
    },
    getPriorityVariant(priority) {
      const variants = {
        High: 'danger',
        Medium: 'warning', 
        Low: 'muted',
        Critical: 'danger',
      };
      return variants[priority] || 'muted';
    },
  },
};
</script>

<template>
  <div 
    class="suggestion-card gl-border gl-rounded-base gl-p-4 gl-cursor-pointer"
    :class="cardClasses"
    @click="handleCardClick"
  >
    <div class="gl-display-flex gl-align-items-start gl-mb-3">
      <div class="suggestion-content gl-flex-grow-1">

        <gl-button
          class="gl-absolute gl-right-6"
          variant="default"
          category="tertiary"
          size="small"
          icon="close"
          aria-label="Dismiss suggestion"
          @click.stop="$emit('dismiss', suggestion.id)"
        />
        <h6 class="suggestion-title gl-font-weight-semibold gl-m-0 gl-mb-2">
          {{ suggestion.title }}
        </h6>
        
        <p class="suggestion-description gl-font-sm gl-text-subtle gl-m-0 gl-mb-3">
          {{ suggestion.description }}
        </p>

        <div class="suggestion-metadata gl-display-flex gl-align-items-center gl-font-sm !gl-text-subtle">
          <gl-badge 
            v-if="suggestion.priority"
            :variant="getPriorityVariant(suggestion.priority)"
            size="sm"
            class="gl-mr-2"
          >
            {{ suggestion.priority }}
          </gl-badge>
          
          <span v-if="suggestion.estimatedTime" class="gl-mr-3">
            <gl-icon name="timer" size="12" class="gl-mr-1" />
            {{ suggestion.estimatedTime }}
          </span>
          
          <span v-if="suggestion.confidence" class="gl-mr-3">
            <gl-icon name="check-circle" size="12" class="gl-mr-1" />
            {{ suggestion.confidence }}% confidence
          </span>
        </div>
      </div>

    </div>

    <div class="suggestion-actions gl-flex gl-space-x-2 gl-items-start">
      <gl-button
        v-for="action in suggestion.actions"
        :key="action.id"
        :variant="action.primary ? 'confirm' : 'default'"
        :category="action.primary ? 'primary' : 'secondary'"
        size="small"
        :loading="isActionLoading(action.id)"
        @click.stop="handleActionClick(action)"
      >
        {{ action.label }}
      </gl-button>
    </div>

    <div v-if="suggestion.isRunning" class="suggestion-progress gl-mt-3">
      <gl-progress-bar 
        :value="suggestion.progress || 0"
        :variant="suggestion.progress === 100 ? 'success' : 'primary'"
      />
      <p class="gl-font-sm gl-text-gray-600 gl-mt-2 gl-mb-0">
        {{ suggestion.progressMessage || 'Processing...' }}
      </p>
    </div>
  </div>
</template>
