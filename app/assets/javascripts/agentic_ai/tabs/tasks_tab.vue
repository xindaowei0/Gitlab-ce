<script>
import {
  GlIcon,
  GlBadge,
  GlProgressBar,
  GlButton,
  GlEmptyState,
} from '@gitlab/ui';

export default {
  name: 'TasksTab',
  components: {
    GlIcon,
    GlBadge,
    GlProgressBar,
    GlButton,
    GlEmptyState,
  },
  props: {
    activeTasks: {
      type: Array,
      default: () => [],
    },
  },
  computed: {
    completedTasks() {
      return [
        {
          id: 999,
          title: 'Security Vulnerability Scan',
          description: 'Scanned 847 dependencies for known vulnerabilities',
          status: 'Completed',
          completedAt: new Date(Date.now() - 2 * 60 * 60 * 1000),
        },
      ];
    },
  },
  methods: {
    getStatusVariant(status) {
      const variants = {
        Running: 'info',
        Queued: 'muted',
        Paused: 'warning',
        Failed: 'danger',
        Completed: 'success',
      };
      return variants[status] || 'muted';
    },
    pauseTask(task) {
      this.$emit('task-action', {
        action: 'pause',
        taskId: task.id,
      });
    },
    cancelTask(task) {
      this.$emit('task-action', {
        action: 'cancel',
        taskId: task.id,
      });
    },
    viewTaskDetails(task) {
      this.$emit('task-action', {
        action: 'view-details',
        taskId: task.id,
      });
    },
    formatCompletionTime(timestamp) {
      const now = new Date();
      const completed = new Date(timestamp);
      const diffInHours = Math.floor((now - completed) / (1000 * 60 * 60));
      
      if (diffInHours < 1) {
        return 'just now';
      } else if (diffInHours === 1) {
        return '1 hour ago';
      } else if (diffInHours < 24) {
        return `${diffInHours} hours ago`;
      }
      return completed.toLocaleDateString();
    },
  },
};
</script>

<template>
  <div class="tasks-tab gl-px-4">
    <div v-if="activeTasks.length" class="tasks-section gl-mb-6">
      <h5 class="gl-font-weight-semibold gl-mb-4">
        <gl-icon name="list-task" class="gl-mr-2" />
        Active tasks ({{ activeTasks.length }})
      </h5>
      
      <div class="tasks-list">
        <div
          v-for="task in activeTasks"
          :key="task.id"
          class="task-card gl-border gl-rounded-base gl-p-4 gl-mb-3"
        >
          <div class="gl-display-flex gl-align-items-start gl-justify-content-between gl-mb-3">
            <gl-badge
              :variant="getStatusVariant(task.status)"
              size="sm"
            >
              {{ task.status }}
            </gl-badge>
            <div>
              <h5 class="task-title gl-font-weight-semibold gl-mb-1">
                {{ task.title }}
              </h5>
              <p class="task-description gl-text-subtle gl-font-sm gl-mb-0">
                {{ task.description }}
              </p>
            </div>
          </div>

          <div class="task-progress gl-mb-3">
            <gl-progress-bar
              :value="task.progress"
              :variant="task.progress === 100 ? 'success' : 'primary'"
              height="8px"
            />
          </div>

          <div class="task-metadata gl-display-flex gl-align-items-center gl-justify-content-between gl-font-sm gl-text-subtle">
            <span>
              <gl-icon name="clock" size="12" class="gl-mr-1" />
              {{ task.startTime }}
            </span>
            
            <div class="gl-flex gl-space-x-2 gl-mt-4">
              <gl-button
                v-if="task.status === 'Running'"
                variant="default"
                category="secondary"
                size="small"
                @click="pauseTask(task)"
              >
                <gl-icon name="pause" />
              </gl-button>
              
              <gl-button
                variant="default"
                category="secondary"
                size="small"
                class="gl-ml-2"
                @click="viewTaskDetails(task)"
              >
                <gl-icon name="eye" />
              </gl-button>
              
              <gl-button
                variant="danger"
                category="secondary"
                size="small"
                class="gl-ml-2"
                @click="cancelTask(task)"
              >
                <gl-icon name="close" />
              </gl-button>
            </div>
          </div>
        </div>
      </div>
    </div>

    <div v-if="completedTasks.length" class="tasks-section">
      <h5 class="gl-font-weight-semibold gl-mb-4">
        <gl-icon name="check-circle" class="gl-mr-2" />
        Completed Tasks ({{ completedTasks.length }})
      </h5>
      
      <div class="tasks-list">
        <div
          v-for="task in completedTasks"
          :key="task.id"
          class="task-card gl-border gl-rounded-base gl-p-4 gl-mb-3 gl-opacity-75"
        >
          <div class="task-header gl-display-flex gl-align-items-start gl-justify-content-between gl-mb-2">
            <gl-badge variant="success" size="sm">
              Completed
            </gl-badge>
            <div>
              <h5 class="task-title gl-font-weight-semibold gl-mb-1">
                {{ task.title }}
              </h5>
              <p class="task-description gl-text-gray-600 gl-font-sm gl-mb-0">
                {{ task.description }}
              </p>
            </div>
          </div>

          <div class="task-metadata gl-display-flex gl-align-items-center gl-justify-content-between gl-font-sm gl-text-gray-500">
            <span>
              <gl-icon name="calendar" size="12" class="gl-mr-1" />
              Completed {{ formatCompletionTime(task.completedAt) }}
            </span>
            
            <gl-button
              variant="default"
              category="tertiary"
              size="small"
              @click="viewTaskDetails(task)"
            >
              <gl-icon name="external-link" size="12" />
              View Results
            </gl-button>
          </div>
        </div>
      </div>
    </div>

    <gl-empty-state
      v-if="!activeTasks.length && !completedTasks.length"
      title="No tasks running"
      description="Tasks will appear here when the agent starts working on suggestions or chat requests."
      :svg-height="150"
    />
  </div>
</template>

<style lang="scss" scoped>
.tasks-tab {
  height: 100%;
  overflow-y: auto;
}

.task-card {
  border: 1px solid var(--gl-border-color-default);
  background: var(--gl-background-color-default);
  transition: all 0.2s ease;
  
  &:hover {
    border-color: var(--gl-border-color-strong);
    box-shadow: 0 2px 4px rgba(0, 0, 0, 0.08);
  }
}
</style>